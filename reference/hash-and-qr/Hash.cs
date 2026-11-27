// >>> doc
#nullable enable
using System;
using System.Collections.Generic;
using System.Linq;
using System.Security.Cryptography;
using System.Text;

public static class Hash
{
    public static readonly IReadOnlyList<string> RegistrationFields = Array.AsReadOnly(new[] {
        "IDEmisorFactura", "NumSerieFactura", "FechaExpedicionFactura", "TipoFactura",
        "CuotaTotal", "ImporteTotal", "Huella", "FechaHoraHusoGenRegistro" });
    public static readonly IReadOnlyList<string> CancellationFields = Array.AsReadOnly(new[] {
        "IDEmisorFacturaAnulada", "NumSerieFacturaAnulada", "FechaExpedicionFacturaAnulada",
        "Huella", "FechaHoraHusoGenRegistro" });

    // Like String.trim() in the AEAT Java example: characters 0 to 32 (space, tab, CR, LF...)
    private static readonly char[] TrimChars = Enumerable.Range(0, 33).Select(c => (char)c).ToArray();

    public static string HashInput(IReadOnlyList<string> names, IReadOnlyList<string?> values)
    {
        // name=value joined with "&"; value trimmed; missing or empty -> "name="
        if (names.Count != values.Count)
            throw new ArgumentException("Exactly one value per field is required");
        return string.Join("&", names.Select((name, i) => name + "=" + (values[i] ?? "").Trim(TrimChars)));
    }

    public static string ComputeHash(IReadOnlyList<string> names, IReadOnlyList<string?> values)
    {
        byte[] bytes = Encoding.UTF8.GetBytes(HashInput(names, values));
        // Convert.ToHexString (.NET 5+) already returns uppercase
        return Convert.ToHexString(SHA256.HashData(bytes));
    }
}
// <<< doc
