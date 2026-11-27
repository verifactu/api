program CreateIssuer;

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Classes, System.Net.HttpClient, System.Net.URLClient;

var
  Client: THTTPClient;
  Response: IHTTPResponse;
  Body: TStringStream;
begin
  Client := THTTPClient.Create;
  Body := TStringStream.Create(
    '{' +
    '  "nif": "89890001K",' +
    '  "legal_name": "Tienda Ejemplo SL",' +
    '  "reference": "customer-1042",' +
    '  "user_ref": "user-77",' +
    '  "issuance_model": "own"' +
    '}', TEncoding.UTF8);
  try
    Response := Client.Post('https://api.verifactu.com/v1/issuers', Body, nil,
      [TNetHeader.Create('Authorization', 'Bearer ' + GetEnvironmentVariable('VERIFACTU_API_KEY')),
       TNetHeader.Create('Idempotency-Key', 'issuer-customer-1042'),
       TNetHeader.Create('Content-Type', 'application/json')]);
    Writeln(Response.StatusCode);
    Writeln(Response.ContentAsString(TEncoding.UTF8));
  finally
    Body.Free;
    Client.Free;
  end;
end.
