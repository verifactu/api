// Minimal reader of vectors.json for the tests in hash.dpr and qr.dpr
// (not part of the published code). Walks the JSON strings and booleans in order.
unit VectorReader;
{$IFDEF FPC}{$MODE DELPHIUNICODE}{$ENDIF}

interface

type
  TTextArray = array of string;
  TVector = record
    Id, Kind, Expected: string;
    Values: TTextArray; // "fields" (hash) or "inputs" (qr)
    Verifiable, Production: Boolean;
  end;
  TVectors = array of TVector;

function ReadVectors(const Path, Section: string): TVectors;

implementation

uses
  {$IFDEF FPC}Classes, SysUtils{$ELSE}System.Classes, System.SysUtils{$ENDIF};

function Tokens(const Text: string): TTextArray;
var
  I, Last: Integer;
  Value: string;
begin
  Result := nil;
  I := 1;
  while I <= Length(Text) do
  begin
    if Text[I] = '"' then
    begin
      Value := '';
      Last := I + 1;
      while Text[Last] <> '"' do
      begin
        if Text[Last] <> '\' then
          Value := Value + Text[Last]
        else
        begin
          Inc(Last);
          case Text[Last] of
            't': Value := Value + #9;
            'r': Value := Value + #13;
            'n': Value := Value + #10;
            '"', '\', '/': Value := Value + Text[Last];
            'u':
              begin
                Value := Value + Char(StrToInt('$' + Copy(Text, Last + 1, 4)));
                Inc(Last, 4);
              end;
          else
            raise Exception.Create('unsupported escape');
          end;
        end;
        Inc(Last);
      end;
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Value;
      I := Last + 1;
    end
    else if Copy(Text, I, 4) = 'true' then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := '#true';
      Inc(I, 4);
    end
    else if Copy(Text, I, 5) = 'false' then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := '#false';
      Inc(I, 5);
    end
    else
      Inc(I);
  end;
end;

function ReadVectors(const Path, Section: string): TVectors;
var
  Lines: TStringList;
  F: TTextArray;
  I: Integer;
  Inside: Boolean;
  V: TVector;
begin
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(Path, TEncoding.UTF8);
    F := Tokens(Lines.Text);
  finally
    Lines.Free;
  end;
  Result := nil;
  Inside := False;
  I := 0;
  while I <= High(F) do
  begin
    if (F[I] = 'hash') or (F[I] = 'qr') then
      Inside := F[I] = Section
    else if Inside then
    begin
      if F[I] = 'id' then begin V := Default(TVector); Inc(I); V.Id := F[I]; end
      else if F[I] = 'type' then begin Inc(I); V.Kind := F[I]; end
      else if F[I] = 'verifiable' then begin Inc(I); V.Verifiable := F[I] = '#true'; end
      else if F[I] = 'production' then begin Inc(I); V.Production := F[I] = '#true'; end
      else if (F[I] = 'fields') or (F[I] = 'inputs') then
        while F[I + 1] <> 'expected' do
        begin
          Inc(I);
          SetLength(V.Values, Length(V.Values) + 1);
          V.Values[High(V.Values)] := F[I];
        end
      else if F[I] = 'expected' then
      begin
        Inc(I);
        V.Expected := F[I];
        SetLength(Result, Length(Result) + 1);
        Result[High(Result)] := V;
      end;
    end;
    Inc(I);
  end;
end;

end.
