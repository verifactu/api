// >>> doc
#nullable enable
using System;

public static class Qr
{
    private static string QrBase(bool verifiable, bool production) => (verifiable, production) switch
    {
        (true, false) => "https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR?",
        (true, true) => "https://www2.agenciatributaria.gob.es/wlpl/TIKE-CONT/ValidarQR?",
        (false, false) => "https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQRNoVerifactu?",
        (false, true) => "https://www2.agenciatributaria.gob.es/wlpl/TIKE-CONT/ValidarQRNoVerifactu?",
    };

    // Same as java.net.URLEncoder.encode(value, "UTF-8"):
    // keeps letters, digits and . - * _ ; space becomes "+"
    public static string EncodeParam(string value) =>
        Uri.EscapeDataString(value).Replace("%20", "+").Replace("%2A", "*").Replace("~", "%7E");

    public static string QrUrl(string nif, string numserie, string fecha, string importe,
        bool verifiable = true, bool production = true) =>
        QrBase(verifiable, production) + "nif=" + EncodeParam(nif) + "&numserie=" + EncodeParam(numserie)
        + "&fecha=" + EncodeParam(fecha) + "&importe=" + EncodeParam(importe);
}
// <<< doc
