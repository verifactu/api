// Compatibility unit ONLY for checking hash.dpr with Free Pascal 3.2.2, which does not ship
// System.Hash. It mimics the part of Delphi's THashSHA2 used by the published code
// (Create, Update with TBytes, lowercase HashAsString) with a SHA-256 per FIPS 180-4.
// Not used in Delphi: there System.Hash is the RTL unit.
unit System.Hash;
{$MODE DELPHIUNICODE}{$MODESWITCH ADVANCEDRECORDS}{$Q-}{$R-}

interface

uses
  SysUtils;

type
  THashSHA2 = record
  public type
    TSHA2Version = (SHA224, SHA256, SHA384, SHA512, SHA512_224, SHA512_256);
  private
    FData: TBytes;
  public
    class function Create(AHashVersion: TSHA2Version = TSHA2Version.SHA256): THashSHA2; static;
    procedure Update(const AData: TBytes; ALength: Cardinal = 0);
    function HashAsString: string;
  end;

implementation

const
  K: array[0..63] of LongWord = (
    $428a2f98, $71374491, $b5c0fbcf, $e9b5dba5, $3956c25b, $59f111f1, $923f82a4, $ab1c5ed5,
    $d807aa98, $12835b01, $243185be, $550c7dc3, $72be5d74, $80deb1fe, $9bdc06a7, $c19bf174,
    $e49b69c1, $efbe4786, $0fc19dc6, $240ca1cc, $2de92c6f, $4a7484aa, $5cb0a9dc, $76f988da,
    $983e5152, $a831c66d, $b00327c8, $bf597fc7, $c6e00bf3, $d5a79147, $06ca6351, $14292967,
    $27b70a85, $2e1b2138, $4d2c6dfc, $53380d13, $650a7354, $766a0abb, $81c2c92e, $92722c85,
    $a2bfe8a1, $a81a664b, $c24b8b70, $c76c51a3, $d192e819, $d6990624, $f40e3585, $106aa070,
    $19a4c116, $1e376c08, $2748774c, $34b0bcb5, $391c0cb3, $4ed8aa4a, $5b9cca4f, $682e6ff3,
    $748f82ee, $78a5636f, $84c87814, $8cc70208, $90befffa, $a4506ceb, $bef9a3f7, $c67178f2);

function Rotr(X: LongWord; N: Integer): LongWord; inline;
begin
  Result := (X shr N) or (X shl (32 - N));
end;

class function THashSHA2.Create(AHashVersion: TSHA2Version): THashSHA2;
begin
  if AHashVersion <> TSHA2Version.SHA256 then
    raise ENotSupportedException.Create('The compatibility unit only implements SHA256');
  Result.FData := nil;
end;

procedure THashSHA2.Update(const AData: TBytes; ALength: Cardinal);
var
  N, Start: Integer;
begin
  if ALength = 0 then
    N := Length(AData)
  else
    N := ALength;
  Start := Length(FData);
  SetLength(FData, Start + N);
  if N > 0 then
    Move(AData[0], FData[Start], N);
end;

function THashSHA2.HashAsString: string;
var
  M: TBytes;
  H: array[0..7] of LongWord;
  W: array[0..63] of LongWord;
  A, B, C, D, E, F, G, HH, T1, T2, S0, S1: LongWord;
  Bits: QWord;
  Len, Block, I: Integer;
begin
  H[0] := $6a09e667; H[1] := $bb67ae85; H[2] := $3c6ef372; H[3] := $a54ff53a;
  H[4] := $510e527f; H[5] := $9b05688c; H[6] := $1f83d9ab; H[7] := $5be0cd19;
  // Padding: 0x80, zeros and the length in bits (64 bits, big-endian)
  Len := Length(FData);
  Bits := QWord(Len) * 8;
  SetLength(M, ((Len + 8) div 64 + 1) * 64);
  FillChar(M[0], Length(M), 0);
  if Len > 0 then
    Move(FData[0], M[0], Len);
  M[Len] := $80;
  for I := 0 to 7 do
    M[Length(M) - 1 - I] := Byte(Bits shr (8 * I));
  Block := 0;
  while Block < Length(M) do
  begin
    for I := 0 to 15 do
      W[I] := (LongWord(M[Block + 4 * I]) shl 24) or (LongWord(M[Block + 4 * I + 1]) shl 16)
        or (LongWord(M[Block + 4 * I + 2]) shl 8) or LongWord(M[Block + 4 * I + 3]);
    for I := 16 to 63 do
    begin
      S0 := Rotr(W[I - 15], 7) xor Rotr(W[I - 15], 18) xor (W[I - 15] shr 3);
      S1 := Rotr(W[I - 2], 17) xor Rotr(W[I - 2], 19) xor (W[I - 2] shr 10);
      W[I] := W[I - 16] + S0 + W[I - 7] + S1;
    end;
    A := H[0]; B := H[1]; C := H[2]; D := H[3]; E := H[4]; F := H[5]; G := H[6]; HH := H[7];
    for I := 0 to 63 do
    begin
      S1 := Rotr(E, 6) xor Rotr(E, 11) xor Rotr(E, 25);
      T1 := HH + S1 + ((E and F) xor ((not E) and G)) + K[I] + W[I];
      S0 := Rotr(A, 2) xor Rotr(A, 13) xor Rotr(A, 22);
      T2 := S0 + ((A and B) xor (A and C) xor (B and C));
      HH := G; G := F; F := E; E := D + T1; D := C; C := B; B := A; A := T1 + T2;
    end;
    Inc(H[0], A); Inc(H[1], B); Inc(H[2], C); Inc(H[3], D);
    Inc(H[4], E); Inc(H[5], F); Inc(H[6], G); Inc(H[7], HH);
    Inc(Block, 64);
  end;
  Result := '';
  for I := 0 to 7 do
    Result := Result + LowerCase(IntToHex(H[I], 8));
end;

end.
