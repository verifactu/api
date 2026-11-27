import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;

public class CreateIssuer {
    public static void main(String[] args) throws Exception {
        String body = """
            {
              "nif": "89890001K",
              "legal_name": "Tienda Ejemplo SL",
              "reference": "customer-1042",
              "user_ref": "user-77",
              "issuance_model": "own"
            }
            """;
        HttpRequest request = HttpRequest.newBuilder(URI.create("https://api.verifactu.com/v1/issuers"))
            .header("Authorization", "Bearer " + System.getenv("VERIFACTU_API_KEY"))
            .header("Idempotency-Key", "issuer-customer-1042")
            .header("Content-Type", "application/json")
            .POST(HttpRequest.BodyPublishers.ofString(body))
            .build();
        HttpResponse<String> response = HttpClient.newHttpClient()
            .send(request, HttpResponse.BodyHandlers.ofString());
        System.out.println(response.statusCode());
        System.out.println(response.body());
    }
}
