using var client = new HttpClient();
using var request = new HttpRequestMessage(HttpMethod.Get, "https://api.verifactu.com/v1/webhooks/wh_01JDV6Q4M3T9X2Y8Z7W5K1N0PB/deliveries");
request.Headers.Add("Authorization", "Bearer " + Environment.GetEnvironmentVariable("VERIFACTU_API_KEY"));
using var response = await client.SendAsync(request);
Console.WriteLine((int)response.StatusCode);
Console.WriteLine(await response.Content.ReadAsStringAsync());
