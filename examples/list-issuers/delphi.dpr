program ListIssuers;

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Classes, System.Net.HttpClient, System.Net.URLClient;

var
  Client: THTTPClient;
  Response: IHTTPResponse;
begin
  Client := THTTPClient.Create;
  try
    Response := Client.Get('https://api.verifactu.com/v1/issuers?nif=89890001K', nil,
      [TNetHeader.Create('Authorization', 'Bearer ' + GetEnvironmentVariable('VERIFACTU_API_KEY'))]);
    Writeln(Response.StatusCode);
    Writeln(Response.ContentAsString(TEncoding.UTF8));
  finally
    Client.Free;
  end;
end.
