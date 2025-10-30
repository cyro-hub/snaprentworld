import axios from "axios";
import { Services } from "./services";
import ExchangeRate, { ExchangeRateDocument } from "../models/exchangeRate";
import { countriesData } from "../constants/countriesData";

export default class ExchangeRateService extends Services<ExchangeRateDocument> {
  private API_URL =
    process.env.EXCHANGE_API_URL || "https://api.exchangerate.host/live";

  private ACCESS_KEY = process.env.EXCHANGE_ACCESS_KEY;

  constructor() {
    super(ExchangeRate);
  }

  public async getLatestRates() {
    return await this.model
      .findOne()
      .sort({ createdAt: -1 })
      .lean<ExchangeRateDocument>()
      .exec();
  }

  public async getSpecificCountryRates(country: string) {
    const result = await this.model.findOne(
      { "quotes.country": { $regex: new RegExp(`^${country}$`, "i") } },
      { "quotes.$": 1, _id: 0 },
      { sort: { timestamp: -1 } }
    );

    return result?.quotes?.[0] ?? null;
  }

  public async updateRates() {
    const data = await this._fetchRatesFromApi();

    if (data.success) {
      return await this.model.create(data);
    }
    return;
  }

  private async _fetchRatesFromApi() {
    const response = await axios.get(this.API_URL, {
      params: {
        access_key: this.ACCESS_KEY,
        source: "EUR",
      },
    });

    const data = response.data;

    const quotesArray = Object.entries(data.quotes).map(([currency, rate]) => {
      const currencyCode = currency.substring(3);
      const country = countriesData.find(
        (country) => country.currency === currencyCode
      );

      return {
        currency: currencyCode,
        country: country ? country.name : null,
        countryCode: country ? country.code : null,
        rate: data.quotes[currency],
        symbol: country ? country.symbol : null,
      };
    });

    return {
      ...data,
      quotes: quotesArray,
    };
  }
}
