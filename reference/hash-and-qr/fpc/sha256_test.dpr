// Checks the compatibility unit against the FIPS 180-4 examples (not part of the published code).
program sha256_test;
{$MODE DELPHIUNICODE}{$CODEPAGE UTF8}
uses
  cwstring, SysUtils, System.Hash;

function Sha(const S: string): string;
var
  H: THashSHA2;
begin
  H := THashSHA2.Create(THashSHA2.TSHA2Version.SHA256);
  H.Update(TEncoding.UTF8.GetBytes(S));
  Result := H.HashAsString;
end;

var
  Ok: Integer;
procedure Check(const AName, AInput, AExpected: string);
begin
  if Sha(AInput) = AExpected then begin Writeln('[OK] ', AName); Inc(Ok); end
  else Writeln('[FAIL] ', AName, ': ', Sha(AInput));
end;

begin
  Ok := 0;
  Check('FIPS empty', '', 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855');
  Check('FIPS abc', 'abc', 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad');
  Check('FIPS 448 bits', 'abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq',
    '248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1');
  Check('FIPS 896 bits', 'abcdefghbcdefghicdefghijdefghijkefghijklfghijklmghijklmnhijklmnoijklmnopjklmnopqklmnopqrlmnopqrsmnopqrstnopqrstu',
    'cf5b16a778af8380036ce59e7b0492370b249b11e8f07a51afac45037afee9d1');
  Writeln('sha256 compat: ', Ok, '/4');
  if Ok <> 4 then Halt(1);
end.
