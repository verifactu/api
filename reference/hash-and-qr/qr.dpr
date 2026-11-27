program qr;
{$IFDEF FPC}{$MODE DELPHIUNICODE}{$CODEPAGE UTF8}{$ELSE}{$APPTYPE CONSOLE}{$ENDIF}

// Tests the region between the ">>> doc" and "<<< doc" markers against vectors.json.
uses
  {$IFDEF FPC}cwstring, SysUtils,{$ELSE}System.SysUtils,{$ENDIF}
  VectorReader;

// >>> doc
// Requires: uses System.SysUtils;
const
  // QR_BASES[Verifiable, Production]
  QR_BASES: array[Boolean, Boolean] of string = (
    ('https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQRNoVerifactu?',
     'https://www2.agenciatributaria.gob.es/wlpl/TIKE-CONT/ValidarQRNoVerifactu?'),
    ('https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR?',
     'https://www2.agenciatributaria.gob.es/wlpl/TIKE-CONT/ValidarQR?'));

function EncodeParam(const Value: string): string;
var
  B: Byte;
begin
  // Same as java.net.URLEncoder.encode(value, "UTF-8"), byte by byte over UTF-8:
  // keeps letters, digits and . - * _ ; space becomes "+"
  Result := '';
  for B in TEncoding.UTF8.GetBytes(Value) do
    case Chr(B) of
      'A'..'Z', 'a'..'z', '0'..'9', '.', '-', '*', '_':
        Result := Result + Chr(B);
      ' ':
        Result := Result + '+';
    else
      Result := Result + '%' + IntToHex(B, 2);
    end;
end;

function QrUrl(const Nif, NumSerie, Fecha, Importe: string;
  Verifiable: Boolean = True; Production: Boolean = True): string;
begin
  Result := QR_BASES[Verifiable, Production] + 'nif=' + EncodeParam(Nif) +
    '&numserie=' + EncodeParam(NumSerie) + '&fecha=' + EncodeParam(Fecha) +
    '&importe=' + EncodeParam(Importe);
end;
// <<< doc

var
  Vectors: TVectors;
  V: TVector;
  U, Res: string;
  Ok, C: Integer;
begin
  if ParamStr(1) = '--enc' then
  begin
    for C := 32 to 126 do
      Writeln(EncodeParam(Chr(C)));
    Writeln(EncodeParam('ñÁ€😀'));
    Exit;
  end;
  Vectors := ReadVectors(ParamStr(1), 'qr');
  Ok := 0;
  for V in Vectors do
  begin
    U := QrUrl(V.Values[0], V.Values[1], V.Values[2], V.Values[3], V.Verifiable, V.Production);
    if U = V.Expected then begin Res := 'OK'; Inc(Ok); end else Res := 'FAIL';
    Writeln('[', Res, '] ', V.Id, ': ', U);
  end;
  Writeln('delphi qr: ', Ok, '/', Length(Vectors));
  if Ok <> Length(Vectors) then
    Halt(1);
end.
