program Redeliver;

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Classes, System.Net.HttpClient, System.Net.URLClient;

var
  Client: THTTPClient;
  Response: IHTTPResponse;
  Body: TStringStream;
begin
  Client := THTTPClient.Create;
  Body := TStringStream.Create('', TEncoding.UTF8);
  try
    Response := Client.Post('https://api.verifactu.com/v1/webhooks/deliveries/dlv_418/redeliver', Body, nil,
      [TNetHeader.Create('Authorization', 'Bearer ' + GetEnvironmentVariable('VERIFACTU_API_KEY')),
       TNetHeader.Create('Idempotency-Key', 'redeliver-dlv-418')]);
    Writeln(Response.StatusCode);
    Writeln(Response.ContentAsString(TEncoding.UTF8));
  finally
    Body.Free;
    Client.Free;
  end;
end.
