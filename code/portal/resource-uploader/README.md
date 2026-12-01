[![Quality Gate Status](https://sonarcloud.io/api/project_badges/measure?project=EL-BID_transformar-resource-uploader&metric=alert_status)](https://sonarcloud.io/summary/new_code?id=EL-BID_transformar-resource-uploader)

# Transformar - Resource Uploader

A script to run a single time on a new environment deployment to populate all necessary resources into the API.

Check out the [uploading resources](https://el-bid.github.io/transformar-docs/backend/deployment/resource-upload/) section of the [backend documentation](https://el-bid.github.io/transformar-docs/backend) for more information on how to use this.

## Instructions

Clone this repo:

```text
git clone https://github.com/EL-BID/transformar-resource-uploader
```

Install the dependencies:

```text
npm install
```

Rename `config.sample.json` to `config.json` and make sure to update the value of `API_URL` with the API's base URL and `TOKEN` with the access token
of a user with administrator rights.

Finally, run the script with:

```text
npm run upload -- --all
```

This will upload all resources in one run.

If you want to upload specific resources you may specify them with the following flags:

```text
--climates,
--currencies,
--locations,
--source_classes,
--source_sub_classes,
--source_types,
--sustainable_development_goals,
--trl_eu
```

## Other Scripts

You don't need to run any of these scripts, however a description of their use is included for documentation purposes.

### `npm run generate_countries`

This script will generate a `data/locations.json` file with all the names of the countries returned by the [RestCountries API](https://restcountries.com/v3.1/all').

### `npm run generate_currencies`

This script will generate a `data/currencies.json` file with the currency data that was created manually from the following [Wikipedia page](https://en.wikipedia.org/wiki/List_of_currencies_in_the_Americas).

### `npm run generate_from_csv`

This script will generate `data/*.json` files for the remaining resources based off the `.csv` files located inside the `csv` folder.
