using var client = new HttpClient();
using var request = new HttpRequestMessage(HttpMethod.Get, "https://api.verifactu.com/v1/usage?from=2026-11-01&to=2026-11-30");
request.Headers.Add("Authorization", "Bearer " + Environment.GetEnvironmentVariable("VERIFACTU_API_KEY"));
using var response = await client.SendAsync(request);
Console.WriteLine((int)response.StatusCode);
Console.WriteLine(await response.Content.ReadAsStringAsync());
