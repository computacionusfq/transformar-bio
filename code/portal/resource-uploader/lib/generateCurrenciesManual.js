const path = require('path');
const { saveJson } = require('./utils');

const main = async () => {
  const absoluteFilename = path.join(__dirname, '../data/currencies.json');

  // Taken from here: https://en.wikipedia.org/wiki/List_of_currencies_in_the_Americas
  const currencies = [
    { en: { name: 'Aruban florin', unit: 'AWG' }, es: { name: 'Florín arubeño', unit: 'AWG' }, pt: { name: 'Florim arubano', unit: 'AWG' } },
    { en: { name: 'Argentine peso', unit: 'ARS' }, es: { name: 'Peso argentino', unit: 'ARS' }, pt: { name: 'Peso argentino', unit: 'ARS' } },
    { en: { name: 'Bahamian dollar', unit: 'BSD' }, es: { name: 'Dólar bahameño', unit: 'BSD' }, pt: { name: 'Dólar baamiano', unit: 'BSD' } },
    { en: { name: 'Barbadian dollar', unit: 'BBD' }, es: { name: 'Dólar barbadense', unit: 'BBD' }, pt: { name: 'Dólar barbadense', unit: 'BBD' } },
    { en: { name: 'Bermudian dollar', unit: 'BMD' }, es: { name: 'Dólar bermudeño', unit: 'BMD' }, pt: { name: 'Dólar bermudense', unit: 'BMD' } },
    { en: { name: 'Belize dollar', unit: 'BZD' }, es: { name: 'Dólar beliceño', unit: 'BZD' }, pt: { name: 'Dólar de Belize', unit: 'BZD' } },
    { en: { name: 'Bolivian boliviano', unit: 'BOB' }, es: { name: 'Boliviano', unit: 'BOB' }, pt: { name: 'Boliviano', unit: 'BOB' } },
    { en: { name: 'Brazilian real', unit: 'BRL' }, es: { name: 'Real brasileño', unit: 'BRL' }, pt: { name: 'Real', unit: 'BRL' } },
    { en: { name: 'Canadian dollar', unit: 'CAD' }, es: { name: 'Dólar canadiense', unit: 'CAD' }, pt: { name: 'Dólar canadense', unit: 'CAD' } },
    { en: { name: 'Cayman Islands dollar', unit: 'KYD' }, es: { name: 'Dólar de las Islas Caimán', unit: 'KYD' }, pt: { name: 'Dólar das Ilhas Cayman', unit: 'KYD' } },
    { en: { name: 'Chilean peso', unit: 'CLP' }, es: { name: 'Peso chileno', unit: 'CLP' }, pt: { name: 'Peso chileno', unit: 'CLP' } },
    { en: { name: 'Colombian peso', unit: 'COP' }, es: { name: 'Peso colombiano', unit: 'COP' }, pt: { name: 'Peso colombiano', unit: 'COP' } },
    { en: { name: 'Costa Rican colón', unit: 'CRC' }, es: { name: 'Colón costarricense', unit: 'CRC' }, pt: { name: 'Colón costa-riquenho', unit: 'CRC' } },
    { en: { name: 'Cuban peso', unit: 'CUP' }, es: { name: 'Peso cubano', unit: 'CUP' }, pt: { name: 'Peso cubano', unit: 'CUP' } },
    { en: { name: 'Danish krone', unit: 'DKK' }, es: { name: 'Corona danesa', unit: 'DKK' }, pt: { name: 'Coroa dinamarquesa', unit: 'DKK' } },
    { en: { name: 'Dominican peso', unit: 'DOP' }, es: { name: 'Peso dominicano', unit: 'DOP' }, pt: { name: 'Peso dominicano', unit: 'DOP' } },
    { en: { name: 'Eastern Caribbean dollar', unit: 'XCD' }, es: { name: 'Dólar del Caribe Oriental', unit: 'XCD' }, pt: { name: 'Dólar do Caribe Oriental', unit: 'XCD' } },
    { en: { name: 'Euro', unit: 'EUR' }, es: { name: 'Euro', unit: 'EUR' }, pt: { name: 'Euro', unit: 'EUR' } },
    { en: { name: 'Falkland Islands pound', unit: 'FKP' }, es: { name: 'Libra malvinense', unit: 'FKP' }, pt: { name: 'Libra das Ilhas Malvinas', unit: 'FKP' } },
    { en: { name: 'Guatemalan quetzal', unit: 'GTQ' }, es: { name: 'Quetzal', unit: 'GTQ' }, pt: { name: 'Quetzal', unit: 'GTQ' } },
    { en: { name: 'Guyanese dollar', unit: 'GYD' }, es: { name: 'Dólar guyanés', unit: 'GYD' }, pt: { name: 'Dólar da Guiana', unit: 'GYD' } },
    { en: { name: 'Haitian gourde', unit: 'HTG' }, es: { name: 'Gourde', unit: 'HTG' }, pt: { name: 'Gourde', unit: 'HTG' } },
    { en: { name: 'Honduran lempira', unit: 'HNL' }, es: { name: 'Lempira', unit: 'HNL' }, pt: { name: 'Lempira', unit: 'HNL' } },
    { en: { name: 'Jamaican dollar', unit: 'JMD' }, es: { name: 'Dólar jamaiquino', unit: 'JMD' }, pt: { name: 'Dólar jamaicano', unit: 'JMD' } },
    { en: { name: 'Mexican peso', unit: 'MXN' }, es: { name: 'Peso mexicano', unit: 'MXN' }, pt: { name: 'Peso mexicano', unit: 'MXN' } },
    { en: { name: 'Netherlands Antillean guilder', unit: 'ANG' }, es: { name: 'Florín antillano neerlandés', unit: 'ANG' }, pt: { name: 'Florim das Antilhas Neerlandesas', unit: 'ANG' } },
    { en: { name: 'Nicaraguan córdoba', unit: 'NIO' }, es: { name: 'Córdoba', unit: 'NIO' }, pt: { name: 'Córdoba', unit: 'NIO' } },
    { en: { name: 'Panamanian balboa', unit: 'PAB' }, es: { name: 'Balboa', unit: 'PAB' }, pt: { name: 'Balboa', unit: 'PAB' } },
    { en: { name: 'Paraguayan guaraní', unit: 'PYG' }, es: { name: 'Guaraní', unit: 'PYG' }, pt: { name: 'Guarani', unit: 'PYG' } },
    { en: { name: 'Peruvian sol', unit: 'PEN' }, es: { name: 'Sol', unit: 'PEN' }, pt: { name: 'Sol', unit: 'PEN' } },
    { en: { name: 'Surinamese dollar', unit: 'SRD' }, es: { name: 'Dólar surinamés', unit: 'SRD' }, pt: { name: 'Dólar do Suriname', unit: 'SRD' } },
    { en: { name: 'Trinidad and Tobago dollar', unit: 'TTD' }, es: { name: 'Dólar trinitense', unit: 'TTD' }, pt: { name: 'Dólar de Trindade e Tobago', unit: 'TTD' } },
    { en: { name: 'Pound', unit: 'GBP' }, es: { name: 'Libra esterlina', unit: 'GBP' }, pt: { name: 'Libra esterlina', unit: 'GBP' } },
    { en: { name: 'United States dollar', unit: 'USD' }, es: { name: 'Dólar estadounidense', unit: 'USD' }, pt: { name: 'Dólar dos Estados Unidos', unit: 'USD' } },
    { en: { name: 'Uruguayan peso', unit: 'UYU' }, es: { name: 'Peso uruguayo', unit: 'UYU' }, pt: { name: 'Peso uruguaio', unit: 'UYU' } },
    { en: { name: 'Venezuelan bolívar', unit: 'VES' }, es: { name: 'Bolívar', unit: 'VES' }, pt: { name: 'Bolívar venezuelano', unit: 'VES' } }
  ];
  
  await saveJson(absoluteFilename, currencies);
  console.log(`Saved currency data in ${absoluteFilename}`);
};

main();
