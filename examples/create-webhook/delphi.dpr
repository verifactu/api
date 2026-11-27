program CreateWebhook;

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
    '  "url": "https://platform.example.com/webhooks/verifactu",' +
    '  "events": [' +
    '    "record.accepted",' +
    '    "record.rejected",' +
    '    "issuer.blocked"' +
    '  ]' +
    '}', TEncoding.UTF8);
  try
    Response := Client.Post('https://api.verifactu.com/v1/webhooks', Body, nil,
      [TNetHeader.Create('Authorization', 'Bearer ' + GetEnvironmentVariable('VERIFACTU_API_KEY')),
       TNetHeader.Create('Idempotency-Key', 'main-webhook'),
       TNetHeader.Create('Content-Type', 'application/json')]);
    Writeln(Response.StatusCode);
    Writeln(Response.ContentAsString(TEncoding.UTF8));
  finally
    Body.Free;
    Client.Free;
  end;
end.
