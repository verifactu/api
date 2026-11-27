using var client = new HttpClient();
using var request = new HttpRequestMessage(HttpMethod.Post, "https://api.verifactu.com/v1/webhooks/deliveries/dlv_418/redeliver");
request.Headers.Add("Authorization", "Bearer " + Environment.GetEnvironmentVariable("VERIFACTU_API_KEY"));
request.Headers.Add("Idempotency-Key", "redeliver-dlv-418");
using var response = await client.SendAsync(request);
Console.WriteLine((int)response.StatusCode);
Console.WriteLine(await response.Content.ReadAsStringAsync());
