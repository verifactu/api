// Minimal JSON reader for vectors.json (objects, arrays, strings with the usual JSON escapes and booleans).
class MiniJson {
    private final String s;
    private int i;

    private MiniJson(String s) { this.s = s; }

    @SuppressWarnings("unchecked")
    static java.util.List<java.util.Map<String, Object>> list(String json, String key) {
        java.util.Map<String, Object> root = (java.util.Map<String, Object>) new MiniJson(json).value();
        return (java.util.List<java.util.Map<String, Object>>) root.get(key);
    }

    private void skipWhitespace() { while (Character.isWhitespace(s.charAt(i))) i++; }

    private Object value() {
        skipWhitespace();
        char c = s.charAt(i);
        if (c == '{') {
            java.util.Map<String, Object> m = new java.util.LinkedHashMap<>();
            i++; skipWhitespace();
            if (s.charAt(i) == '}') { i++; return m; }
            while (true) {
                String k = (String) value(); skipWhitespace(); i++; // ':'
                m.put(k, value()); skipWhitespace();
                if (s.charAt(i++) == '}') return m;
            }
        }
        if (c == '[') {
            java.util.List<Object> l = new java.util.ArrayList<>();
            i++; skipWhitespace();
            if (s.charAt(i) == ']') { i++; return l; }
            while (true) {
                l.add(value()); skipWhitespace();
                if (s.charAt(i++) == ']') return l;
            }
        }
        if (c == '"') {
            StringBuilder r = new StringBuilder();
            i++;
            while (s.charAt(i) != '"') {
                char ch = s.charAt(i++);
                if (ch != '\\') { r.append(ch); continue; }
                char e = s.charAt(i++);
                switch (e) {
                    case 't' -> r.append('\t');
                    case 'r' -> r.append('\r');
                    case 'n' -> r.append('\n');
                    case '"', '\\', '/' -> r.append(e);
                    case 'u' -> { r.append((char) Integer.parseInt(s.substring(i, i + 4), 16)); i += 4; }
                    default -> throw new IllegalStateException("unsupported escape: " + e);
                }
            }
            i++;
            return r.toString();
        }
        if (s.startsWith("true", i)) { i += 4; return Boolean.TRUE; }
        if (s.startsWith("false", i)) { i += 5; return Boolean.FALSE; }
        throw new IllegalStateException("unsupported JSON at " + i);
    }
}
