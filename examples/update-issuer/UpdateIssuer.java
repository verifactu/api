import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;

public class UpdateIssuer {
    public static void main(String[] args) throws Exception {
        String body = """
            {
              "representation": {
                "status": "registered",
                "type": "direct",
                "document_ref": "REP-2026-118",
                "date": "2026-11-02"
              }
            }
            """;
        HttpRequest request = HttpRequest.newBuilder(URI.create("https://api.verifactu.com/v1/issuers/iss_01JDV6Q4M3T9X2Y8Z7W5K1N0PA"))
            .header("Authorization", "Bearer " + System.getenv("VERIFACTU_API_KEY"))
            .header("Content-Type", "application/json")
            .method("PATCH", HttpRequest.BodyPublishers.ofString(body))
            .build();
        HttpResponse<String> response = HttpClient.newHttpClient()
            .send(request, HttpResponse.BodyHandlers.ofString());
        System.out.println(response.statusCode());
        System.out.println(response.body());
    }
}
