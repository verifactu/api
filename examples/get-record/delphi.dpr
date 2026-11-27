program GetRecord;

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Classes, System.Net.HttpClient, System.Net.URLClient;

var
  Client: THTTPClient;
  Response: IHTTPResponse;
begin
  Client := THTTPClient.Create;
  try
    Response := Client.Get('https://api.verifactu.com/v1/records/rec_01JDV7A2B3C4D5E6F7G8H9J0KA', nil,
      [TNetHeader.Create('Authorization', 'Bearer ' + GetEnvironmentVariable('VERIFACTU_API_KEY'))]);
    Writeln(Response.StatusCode);
    Writeln(Response.ContentAsString(TEncoding.UTF8));
  finally
    Client.Free;
  end;
end.
