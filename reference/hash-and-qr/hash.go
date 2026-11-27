package main

// >>> doc
import (
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"strings"
	"unicode/utf8"
)

// RegistrationFields returns the fields of a registration record, in hash order.
func RegistrationFields() []string {
	return []string{"IDEmisorFactura", "NumSerieFactura", "FechaExpedicionFactura",
		"TipoFactura", "CuotaTotal", "ImporteTotal", "Huella", "FechaHoraHusoGenRegistro"}
}

// CancellationFields returns the fields of a cancellation record, in hash order.
func CancellationFields() []string {
	return []string{"IDEmisorFacturaAnulada", "NumSerieFacturaAnulada",
		"FechaExpedicionFacturaAnulada", "Huella", "FechaHoraHusoGenRegistro"}
}

// trim removes characters 0 to 32 (space, tab, CR, LF...) from both ends,
// like String.trim() in the AEAT Java example.
func trim(value string) string {
	return strings.TrimFunc(value, func(r rune) bool { return r <= ' ' })
}

// HashInput joins name=value with "&"; value trimmed; empty -> "name=".
func HashInput(names, values []string) (string, error) {
	if len(names) != len(values) {
		return "", errors.New("exactly one value per field is required")
	}
	parts := make([]string, len(names))
	for i, name := range names {
		parts[i] = name + "=" + trim(values[i])
	}
	text := strings.Join(parts, "&")
	// sha256 works on the raw bytes: the string must be UTF-8
	if !utf8.ValidString(text) {
		return "", errors.New("the string is not valid UTF-8")
	}
	return text, nil
}

// ComputeHash returns the SHA-256 of the string as uppercase hexadecimal (64 characters).
func ComputeHash(names, values []string) (string, error) {
	text, err := HashInput(names, values)
	if err != nil {
		return "", err
	}
	sum := sha256.Sum256([]byte(text))
	return strings.ToUpper(hex.EncodeToString(sum[:])), nil
}

// <<< doc
