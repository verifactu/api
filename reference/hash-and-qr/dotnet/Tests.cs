// Tests Hash.cs and Qr.cs against the official vectors (not part of the published code).
using System;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.Json;

public static class Tests
{
    public static int Main(string[] args)
    {
        Console.OutputEncoding = new UTF8Encoding(false);
        if (args[0] == "enc")
        {
            for (int c = 32; c < 127; c++) Console.WriteLine(Qr.EncodeParam(((char)c).ToString()));
            Console.WriteLine(Qr.EncodeParam("ñÁ€😀"));
            return 0;
        }
        using var doc = JsonDocument.Parse(File.ReadAllText(args[1], Encoding.UTF8));
        int ok = 0, total = 0;
        if (args[0] == "hash")
        {
            foreach (var v in doc.RootElement.GetProperty("hash").EnumerateArray())
            {
                var names = v.GetProperty("type").GetString() == "registration" ? Hash.RegistrationFields : Hash.CancellationFields;
                var fields = v.GetProperty("fields").EnumerateArray().Select(x => x.GetString()).ToArray();
                string h = Hash.ComputeHash(names, fields);
                string res = h == v.GetProperty("expected").GetString() ? "OK" : "FAIL";
                if (res == "OK") ok++;
                total++;
                Console.WriteLine($"[{res}] {v.GetProperty("id").GetString()}: {h}");
            }
            total++;
            try
            {
                Hash.HashInput(Hash.RegistrationFields, Enumerable.Repeat("89890001K", 7).ToList());
                Console.WriteLine("[FAIL] guard: 7 values for 8 fields does not throw");
            }
            catch (ArgumentException)
            {
                Console.WriteLine("[OK] guard: 7 values for 8 fields throws ArgumentException");
                ok++;
            }
            Console.WriteLine($"csharp hash: {ok}/{total}");
        }
        else
        {
            foreach (var v in doc.RootElement.GetProperty("qr").EnumerateArray())
            {
                var d = v.GetProperty("inputs").EnumerateArray().Select(x => x.GetString()!).ToArray();
                string u = Qr.QrUrl(d[0], d[1], d[2], d[3], v.GetProperty("verifiable").GetBoolean(), v.GetProperty("production").GetBoolean());
                string res = u == v.GetProperty("expected").GetString() ? "OK" : "FAIL";
                if (res == "OK") ok++;
                total++;
                Console.WriteLine($"[{res}] {v.GetProperty("id").GetString()}: {u}");
            }
            Console.WriteLine($"csharp qr: {ok}/{total}");
        }
        return ok == total ? 0 : 1;
    }
}
