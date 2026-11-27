import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;

public class CreateWebhook {
    public static void main(String[] args) throws Exception {
        String body = """
            {
              "url": "https://platform.example.com/webhooks/verifactu",
              "events": [
                "record.accepted",
                "record.rejected",
                "issuer.blocked"
              ]
            }
            """;
        HttpRequest request = HttpRequest.newBuilder(URI.create("https://api.verifactu.com/v1/webhooks"))
            .header("Authorization", "Bearer " + System.getenv("VERIFACTU_API_KEY"))
            .header("Idempotency-Key", "main-webhook")
            .header("Content-Type", "application/json")
            .POST(HttpRequest.BodyPublishers.ofString(body))
            .build();
        HttpResponse<String> response = HttpClient.newHttpClient()
            .send(request, HttpResponse.BodyHandlers.ofString());
        System.out.println(response.statusCode());
        System.out.println(response.body());
    }
}
