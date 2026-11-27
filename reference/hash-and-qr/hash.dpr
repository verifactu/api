program hash;
{$IFDEF FPC}{$MODE DELPHIUNICODE}{$CODEPAGE UTF8}{$ELSE}{$APPTYPE CONSOLE}{$ENDIF}

// Tests the region between the ">>> doc" and "<<< doc" markers against vectors.json.
// In Free Pascal, System.Hash is the compatibility unit fpc/system.hash.pas.
uses
  {$IFDEF FPC}cwstring, SysUtils,{$ELSE}System.SysUtils,{$ENDIF}
  System.Hash, VectorReader;

// >>> doc
// Delphi 10 Seattle or later. Requires: uses System.SysUtils, System.Hash;
const
  REGISTRATION_FIELDS: array[0..7] of string = ('IDEmisorFactura', 'NumSerieFactura',
    'FechaExpedicionFactura', 'TipoFactura', 'CuotaTotal', 'ImporteTotal', 'Huella',
    'FechaHoraHusoGenRegistro');
  CANCELLATION_FIELDS: array[0..4] of string = ('IDEmisorFacturaAnulada',
    'NumSerieFacturaAnulada', 'FechaExpedicionFacturaAnulada', 'Huella',
    'FechaHoraHusoGenRegistro');

function HashInput(const Names, Values: array of string): string;
var
  I: Integer;
begin
  // name=value joined with "&"; value trimmed; empty -> "name="
  // Trim removes characters 0 to 32 from both ends, same as String.trim()
  // in the AEAT Java example
  if Length(Names) <> Length(Values) then
    raise EArgumentException.Create('Exactly one value per field is required');
  Result := '';
  for I := 0 to High(Names) do
  begin
    if I > 0 then
      Result := Result + '&';
    Result := Result + Names[I] + '=' + Trim(Values[I]);
  end;
end;

function ComputeHash(const Names, Values: array of string): string;
var
  Sha: THashSHA2;
begin
  Sha := THashSHA2.Create(THashSHA2.TSHA2Version.SHA256);
  Sha.Update(TEncoding.UTF8.GetBytes(HashInput(Names, Values)));
  Result := UpperCase(Sha.HashAsString);
end;
// <<< doc

var
  Vectors: TVectors;
  V: TVector;
  H, Res: string;
  Ok, Total: Integer;
begin
  Vectors := ReadVectors(ParamStr(1), 'hash');
  Ok := 0;
  for V in Vectors do
  begin
    if V.Kind = 'registration' then
      H := ComputeHash(REGISTRATION_FIELDS, V.Values)
    else
      H := ComputeHash(CANCELLATION_FIELDS, V.Values);
    if H = V.Expected then begin Res := 'OK'; Inc(Ok); end else Res := 'FAIL';
    Writeln('[', Res, '] ', V.Id, ': ', H);
  end;
  try
    HashInput(REGISTRATION_FIELDS, ['89890001K', 'a', 'b', 'c', 'd', 'e', 'f']);
    Writeln('[FAIL] guard: 7 values for 8 fields does not raise');
  except
    on EArgumentException do
    begin
      Writeln('[OK] guard: 7 values for 8 fields raises EArgumentException');
      Inc(Ok);
    end;
  end;
  Total := Length(Vectors) + 1;
  Writeln('delphi hash: ', Ok, '/', Total);
  if Ok <> Total then
    Halt(1);
end.
