program UpdateIssuer;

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
    '  "representation": {' +
    '    "status": "registered",' +
    '    "type": "direct",' +
    '    "document_ref": "REP-2026-118",' +
    '    "date": "2026-11-02"' +
    '  }' +
    '}', TEncoding.UTF8);
  try
    Response := Client.Patch('https://api.verifactu.com/v1/issuers/iss_01JDV6Q4M3T9X2Y8Z7W5K1N0PA', Body, nil,
      [TNetHeader.Create('Authorization', 'Bearer ' + GetEnvironmentVariable('VERIFACTU_API_KEY')),
       TNetHeader.Create('Content-Type', 'application/json')]);
    Writeln(Response.StatusCode);
    Writeln(Response.ContentAsString(TEncoding.UTF8));
  finally
    Body.Free;
    Client.Free;
  end;
end.
