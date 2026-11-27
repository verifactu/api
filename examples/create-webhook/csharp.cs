using System.Text;

using var client = new HttpClient();
using var request = new HttpRequestMessage(HttpMethod.Post, "https://api.verifactu.com/v1/webhooks");
request.Headers.Add("Authorization", "Bearer " + Environment.GetEnvironmentVariable("VERIFACTU_API_KEY"));
request.Headers.Add("Idempotency-Key", "main-webhook");
request.Content = new StringContent("""
    {
      "url": "https://platform.example.com/webhooks/verifactu",
      "events": [
        "record.accepted",
        "record.rejected",
        "issuer.blocked"
      ]
    }
    """, Encoding.UTF8, "application/json");
using var response = await client.SendAsync(request);
Console.WriteLine((int)response.StatusCode);
Console.WriteLine(await response.Content.ReadAsStringAsync());
