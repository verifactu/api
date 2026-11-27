// >>> doc
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

public final class Qr {
    private static final String TEST = "https://prewww2.aeat.es/wlpl/TIKE-CONT/";
    private static final String PRODUCTION = "https://www2.agenciatributaria.gob.es/wlpl/TIKE-CONT/";

    private Qr() {
    }

    public static String encodeParam(String value) {
        // The function used by the Java example of the AEAT specification:
        // keeps letters, digits and . - * _ ; space becomes "+"
        return URLEncoder.encode(value, StandardCharsets.UTF_8);
    }

    public static String qrUrl(String nif, String numserie, String fecha, String importe,
                               boolean verifiable, boolean production) {
        String base = (production ? PRODUCTION : TEST)
                + (verifiable ? "ValidarQR?" : "ValidarQRNoVerifactu?");
        return base + "nif=" + encodeParam(nif) + "&numserie=" + encodeParam(numserie)
                + "&fecha=" + encodeParam(fecha) + "&importe=" + encodeParam(importe);
    }
}
// <<< doc

// Test against the official vectors in vectors.json (not part of the published code).
class QrTest {
    public static void main(String[] args) throws Exception {
        if (args.length > 0 && args[0].equals("--enc")) {
            java.io.PrintStream out = new java.io.PrintStream(System.out, true, "UTF-8");
            for (int c = 32; c < 127; c++) out.println(Qr.encodeParam(String.valueOf((char) c)));
            out.println(Qr.encodeParam("ñÁ€😀"));
            return;
        }
        String json = java.nio.file.Files.readString(java.nio.file.Path.of(args.length > 0 ? args[0] : "vectors.json"));
        java.util.List<java.util.Map<String, Object>> vectors = MiniJson.list(json, "qr");
        int ok = 0;
        for (java.util.Map<String, Object> v : vectors) {
            @SuppressWarnings("unchecked")
            java.util.List<String> d = (java.util.List<String>) v.get("inputs");
            String u = Qr.qrUrl(d.get(0), d.get(1), d.get(2), d.get(3),
                    (Boolean) v.get("verifiable"), (Boolean) v.get("production"));
            String res = u.equals(v.get("expected")) ? "OK" : "FAIL";
            if (res.equals("OK")) ok++;
            System.out.println("[" + res + "] " + v.get("id") + ": " + u);
        }
        System.out.println("java qr: " + ok + "/" + vectors.size());
        System.exit(ok == vectors.size() ? 0 : 1);
    }
}
