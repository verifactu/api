import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.HexFormat;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;

public class VerifySignature {
    // >>> doc
    // Needs: java.nio.charset.StandardCharsets, java.security.MessageDigest, java.util.HexFormat,
    // javax.crypto.Mac, javax.crypto.spec.SecretKeySpec
    // header: Verifactu-Signature; body: the raw request body, exactly as received (bytes)
    static boolean signatureIsValid(String secret, String header, byte[] body, long now) throws Exception {
        String t = "", v1 = "";
        for (String part : header.split(",")) {
            if (part.startsWith("t=")) t = part.substring(2);
            if (part.startsWith("v1=")) v1 = part.substring(3);
        }
        if (!t.matches("\\d{1,18}") || Math.abs(now - Long.parseLong(t)) > 300) return false;
        Mac mac = Mac.getInstance("HmacSHA256");
        mac.init(new SecretKeySpec(secret.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
        mac.update((t + ".").getBytes(StandardCharsets.UTF_8));
        String expected = HexFormat.of().formatHex(mac.doFinal(body));
        return MessageDigest.isEqual(expected.getBytes(StandardCharsets.UTF_8), v1.getBytes(StandardCharsets.UTF_8));
    }
    // <<< doc

    public static void main(String[] args) throws Exception {
        String s = System.getenv("WEBHOOK_SECRET"), h = System.getenv("SIGNATURE_HEADER");
        byte[] b = System.getenv("WEBHOOK_BODY").getBytes(StandardCharsets.UTF_8);
        byte[] m = (System.getenv("WEBHOOK_BODY") + " ").getBytes(StandardCharsets.UTF_8);
        long t = Long.parseLong(System.getenv("NOW"));
        System.out.println("valid=" + signatureIsValid(s, h, b, t) + " tampered=" + signatureIsValid(s, h, m, t)
            + " expired=" + signatureIsValid(s, h, b, t + 301));
    }
}
