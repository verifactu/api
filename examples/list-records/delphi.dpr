program ListRecords;

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Classes, System.Net.HttpClient, System.Net.URLClient;

var
  Client: THTTPClient;
  Response: IHTTPResponse;
begin
  Client := THTTPClient.Create;
  try
    Response := Client.Get('https://api.verifactu.com/v1/issuers/iss_01JDV6Q4M3T9X2Y8Z7W5K1N0PA/records?invoice_number=A-2026-0001', nil,
      [TNetHeader.Create('Authorization', 'Bearer ' + GetEnvironmentVariable('VERIFACTU_API_KEY'))]);
    Writeln(Response.StatusCode);
    Writeln(Response.ContentAsString(TEncoding.UTF8));
  finally
    Client.Free;
  end;
end.
