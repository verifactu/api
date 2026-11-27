import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;

public class CreateRecords {
    public static void main(String[] args) throws Exception {
        String body = """
            {
              "records": [
                {
                  "operation": "registration",
                  "reference": "order-5531",
                  "invoice_number": "A-2026-0001",
                  "issue_date": "2026-11-27",
                  "invoice_type": "F1",
                  "description": "Venta de material de oficina",
                  "recipients": [
                    {
                      "name": "Cliente Ejemplo SL",
                      "nif": "89890002E"
                    }
                  ],
                  "lines": [
                    {
                      "regime_key": "01",
                      "qualification": "S1",
                      "tax_rate": "21",
                      "base": "100.00"
                    }
                  ],
                  "total_tax_amount": "21.00",
                  "total_amount": "121.00"
                }
              ]
            }
            """;
        HttpRequest request = HttpRequest.newBuilder(URI.create("https://api.verifactu.com/v1/issuers/iss_01JDV6Q4M3T9X2Y8Z7W5K1N0PA/records"))
            .header("Authorization", "Bearer " + System.getenv("VERIFACTU_API_KEY"))
            .header("Idempotency-Key", "order-5531")
            .header("Content-Type", "application/json")
            .POST(HttpRequest.BodyPublishers.ofString(body))
            .build();
        HttpResponse<String> response = HttpClient.newHttpClient()
            .send(request, HttpResponse.BodyHandlers.ofString());
        System.out.println(response.statusCode());
        System.out.println(response.body());
    }
}
