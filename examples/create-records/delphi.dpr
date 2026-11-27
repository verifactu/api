program CreateRecords;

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
    '  "records": [' +
    '    {' +
    '      "operation": "registration",' +
    '      "reference": "order-5531",' +
    '      "invoice_number": "A-2026-0001",' +
    '      "issue_date": "2026-11-27",' +
    '      "invoice_type": "F1",' +
    '      "description": "Venta de material de oficina",' +
    '      "recipients": [' +
    '        {' +
    '          "name": "Cliente Ejemplo SL",' +
    '          "nif": "89890002E"' +
    '        }' +
    '      ],' +
    '      "lines": [' +
    '        {' +
    '          "regime_key": "01",' +
    '          "qualification": "S1",' +
    '          "tax_rate": "21",' +
    '          "base": "100.00"' +
    '        }' +
    '      ],' +
    '      "total_tax_amount": "21.00",' +
    '      "total_amount": "121.00"' +
    '    }' +
    '  ]' +
    '}', TEncoding.UTF8);
  try
    Response := Client.Post('https://api.verifactu.com/v1/issuers/iss_01JDV6Q4M3T9X2Y8Z7W5K1N0PA/records', Body, nil,
      [TNetHeader.Create('Authorization', 'Bearer ' + GetEnvironmentVariable('VERIFACTU_API_KEY')),
       TNetHeader.Create('Idempotency-Key', 'order-5531'),
       TNetHeader.Create('Content-Type', 'application/json')]);
    Writeln(Response.StatusCode);
    Writeln(Response.ContentAsString(TEncoding.UTF8));
  finally
    Body.Free;
    Client.Free;
  end;
end.
