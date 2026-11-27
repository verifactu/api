const response = await fetch("https://api.verifactu.com/v1/records/rec_01JDV7A2B3C4D5E6F7G8H9J0KA", {
  headers: {
    Authorization: `Bearer ${process.env.VERIFACTU_API_KEY}`,
  },
});
console.log(response.status);
console.log(await response.text());
