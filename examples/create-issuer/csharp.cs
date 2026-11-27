using System.Text;

using var client = new HttpClient();
using var request = new HttpRequestMessage(HttpMethod.Post, "https://api.verifactu.com/v1/issuers");
request.Headers.Add("Authorization", "Bearer " + Environment.GetEnvironmentVariable("VERIFACTU_API_KEY"));
request.Headers.Add("Idempotency-Key", "issuer-customer-1042");
request.Content = new StringContent("""
    {
      "nif": "89890001K",
      "legal_name": "Tienda Ejemplo SL",
      "reference": "customer-1042",
      "user_ref": "user-77",
      "issuance_model": "own"
    }
    """, Encoding.UTF8, "application/json");
using var response = await client.SendAsync(request);
Console.WriteLine((int)response.StatusCode);
Console.WriteLine(await response.Content.ReadAsStringAsync());
