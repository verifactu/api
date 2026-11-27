const response = await fetch("https://api.verifactu.com/v1/issuers?nif=89890001K", {
  headers: {
    Authorization: `Bearer ${process.env.VERIFACTU_API_KEY}`,
  },
});
console.log(response.status);
console.log(await response.text());
