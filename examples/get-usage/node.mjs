const response = await fetch("https://api.verifactu.com/v1/usage?from=2026-11-01&to=2026-11-30", {
  headers: {
    Authorization: `Bearer ${process.env.VERIFACTU_API_KEY}`,
  },
});
console.log(response.status);
console.log(await response.text());
