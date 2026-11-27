// >>> doc
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.HexFormat;
import java.util.List;
import java.util.StringJoiner;

public final class Hash {
    public static final List<String> REGISTRATION_FIELDS = List.of("IDEmisorFactura", "NumSerieFactura",
            "FechaExpedicionFactura", "TipoFactura", "CuotaTotal", "ImporteTotal", "Huella",
            "FechaHoraHusoGenRegistro");
    public static final List<String> CANCELLATION_FIELDS = List.of("IDEmisorFacturaAnulada",
            "NumSerieFacturaAnulada", "FechaExpedicionFacturaAnulada", "Huella",
            "FechaHoraHusoGenRegistro");

    private Hash() {
    }

    public static String hashInput(List<String> names, List<String> values) {
        // name=value joined with "&"; value trimmed; missing or empty -> "name="
        // trim() as in the AEAT Java example: removes characters 0 to 32 from both ends
        if (names.size() != values.size()) {
            throw new IllegalArgumentException("Exactly one value per field is required");
        }
        StringJoiner text = new StringJoiner("&");
        for (int i = 0; i < names.size(); i++) {
            String value = values.get(i) == null ? "" : values.get(i).trim();
            text.add(names.get(i) + "=" + value);
        }
        return text.toString();
    }

    public static String computeHash(List<String> names, List<String> values) {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256")
                    .digest(hashInput(names, values).getBytes(StandardCharsets.UTF_8));
            // HexFormat (Java 17+) is lowercase by default: ask for uppercase
            return HexFormat.of().withUpperCase().formatHex(digest);
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(e); // every JVM ships SHA-256
        }
    }
}
// <<< doc

// Test against the official vectors in vectors.json (not part of the published code).
class HashTest {
    public static void main(String[] args) throws Exception {
        String json = java.nio.file.Files.readString(java.nio.file.Path.of(args.length > 0 ? args[0] : "vectors.json"));
        java.util.List<java.util.Map<String, Object>> vectors = MiniJson.list(json, "hash");
        int ok = 0;
        for (java.util.Map<String, Object> v : vectors) {
            @SuppressWarnings("unchecked")
            java.util.List<String> fields = (java.util.List<String>) v.get("fields");
            List<String> names = "registration".equals(v.get("type")) ? Hash.REGISTRATION_FIELDS : Hash.CANCELLATION_FIELDS;
            String h = Hash.computeHash(names, fields);
            String res = h.equals(v.get("expected")) ? "OK" : "FAIL";
            if (res.equals("OK")) ok++;
            System.out.println("[" + res + "] " + v.get("id") + ": " + h);
        }
        try {
            Hash.hashInput(Hash.REGISTRATION_FIELDS, java.util.Collections.nCopies(7, "89890001K"));
            System.out.println("[FAIL] guard: 7 values for 8 fields does not throw");
        } catch (IllegalArgumentException e) {
            System.out.println("[OK] guard: 7 values for 8 fields throws IllegalArgumentException");
            ok++;
        }
        System.out.println("java hash: " + ok + "/" + (vectors.size() + 1));
        System.exit(ok == vectors.size() + 1 ? 0 : 1);
    }
}
