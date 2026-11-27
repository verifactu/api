using var client = new HttpClient();
using var request = new HttpRequestMessage(HttpMethod.Get, "https://api.verifactu.com/v1/records/rec_01JDV7A2B3C4D5E6F7G8H9J0KA");
request.Headers.Add("Authorization", "Bearer " + Environment.GetEnvironmentVariable("VERIFACTU_API_KEY"));
using var response = await client.SendAsync(request);
Console.WriteLine((int)response.StatusCode);
Console.WriteLine(await response.Content.ReadAsStringAsync());
