using System.Security.Cryptography;
using System.Text;

var s = Environment.GetEnvironmentVariable("WEBHOOK_SECRET")!;
var h = Environment.GetEnvironmentVariable("SIGNATURE_HEADER")!;
var b = Encoding.UTF8.GetBytes(Environment.GetEnvironmentVariable("WEBHOOK_BODY")!);
var m = Encoding.UTF8.GetBytes(Environment.GetEnvironmentVariable("WEBHOOK_BODY")! + " ");
var t = long.Parse(Environment.GetEnvironmentVariable("NOW")!);
Console.WriteLine($"valid={Signature.IsValid(s, h, b, t).ToString().ToLower()} tampered={Signature.IsValid(s, h, m, t).ToString().ToLower()} expired={Signature.IsValid(s, h, b, t + 301).ToString().ToLower()}");

// >>> doc
// Needs: using System.Security.Cryptography; using System.Text;
static class Signature
{
    // header: Verifactu-Signature; body: the raw request body, exactly as received (bytes)
    public static bool IsValid(string secret, string header, byte[] body, long now)
    {
        string t = "", v1 = "";
        foreach (var part in header.Split(','))
        {
            if (part.StartsWith("t=")) t = part[2..];
            if (part.StartsWith("v1=")) v1 = part[3..];
        }
        if (!long.TryParse(t, out var seconds) || Math.Abs(now - seconds) > 300) return false;
        using var hmac = new HMACSHA256(Encoding.UTF8.GetBytes(secret));
        var expected = Convert.ToHexString(hmac.ComputeHash([.. Encoding.UTF8.GetBytes(t + "."), .. body])).ToLowerInvariant();
        return CryptographicOperations.FixedTimeEquals(Encoding.UTF8.GetBytes(expected), Encoding.UTF8.GetBytes(v1));
    }
}
// <<< doc
