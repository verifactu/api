program VerifySignature;

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Hash;

// >>> doc
// Needs: uses System.SysUtils, System.Hash; (THashSHA2.GetHMAC)
// Header: Verifactu-Signature; Body: the raw request body, exactly as received
function SignatureIsValid(const Secret, Header, Body: string; CurrentTime: Int64): Boolean;
var
  Rest, Part, T, V1, Expected: string;
  Seconds: Int64;
  I, Diff: Integer;
begin
  T := '';
  V1 := '';
  Rest := Header + ',';
  while Rest <> '' do
  begin
    I := Pos(',', Rest);
    Part := Copy(Rest, 1, I - 1);
    Delete(Rest, 1, I);
    if Copy(Part, 1, 2) = 't=' then T := Copy(Part, 3, MaxInt);
    if Copy(Part, 1, 3) = 'v1=' then V1 := Copy(Part, 4, MaxInt);
  end;
  if not TryStrToInt64(T, Seconds) or (Abs(CurrentTime - Seconds) > 300) then
    Exit(False);
  Expected := LowerCase(THashSHA2.GetHMAC(T + '.' + Body, Secret));
  if Length(Expected) <> Length(V1) then
    Exit(False);
  Diff := 0;
  for I := 1 to Length(Expected) do
    Diff := Diff or (Ord(Expected[I]) xor Ord(V1[I]));
  Result := Diff = 0;
end;
// <<< doc

var
  S, H, B: string;
  T: Int64;
begin
  S := GetEnvironmentVariable('WEBHOOK_SECRET');
  H := GetEnvironmentVariable('SIGNATURE_HEADER');
  B := GetEnvironmentVariable('WEBHOOK_BODY');
  T := StrToInt64(GetEnvironmentVariable('NOW'));
  Writeln('valid=', LowerCase(BoolToStr(SignatureIsValid(S, H, B, T), True)),
    ' tampered=', LowerCase(BoolToStr(SignatureIsValid(S, H, B + ' ', T), True)),
    ' expired=', LowerCase(BoolToStr(SignatureIsValid(S, H, B, T + 301), True)));
end.
