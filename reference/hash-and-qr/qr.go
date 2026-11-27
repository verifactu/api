package main

// >>> doc
import (
	"net/url"
	"strings"
)

// qrBases[verifiable][production]
var qrBases = map[bool]map[bool]string{
	true: {
		false: "https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQR?",
		true:  "https://www2.agenciatributaria.gob.es/wlpl/TIKE-CONT/ValidarQR?",
	},
	false: {
		false: "https://prewww2.aeat.es/wlpl/TIKE-CONT/ValidarQRNoVerifactu?",
		true:  "https://www2.agenciatributaria.gob.es/wlpl/TIKE-CONT/ValidarQRNoVerifactu?",
	},
}

// EncodeParam gives the same result as java.net.URLEncoder.encode(value, "UTF-8"):
// keeps letters, digits and . - * _ ; space becomes "+"
func EncodeParam(value string) string {
	return strings.NewReplacer("%2A", "*", "~", "%7E").Replace(url.QueryEscape(value))
}

// QRURL returns the URL of the tax QR code with its four parameters encoded.
func QRURL(nif, numserie, fecha, importe string, verifiable, production bool) string {
	return qrBases[verifiable][production] + "nif=" + EncodeParam(nif) +
		"&numserie=" + EncodeParam(numserie) + "&fecha=" + EncodeParam(fecha) +
		"&importe=" + EncodeParam(importe)
}

// <<< doc
