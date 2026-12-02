# Key Insights

**Data:** Olist Brazilian E-Commerce dataset (about Sep 2016 to Sep 2018), 112,105 order lines after cleaning.
**Total revenue analysed:** 15.74M BRL (item price + freight, excluding canceled orders).

## Data caveats

- Sep 2016, Dec 2016 and Sep 2018 contain only 1 order each, and Nov 2016 has no orders. These months are excluded from trend conclusions.
- Month-over-month growth percentages before Feb 2017 are not meaningful because they start from tiny numbers.
- The dataset is a sample of Olist's business, so figures should not be read as the company's full results.
- The dataset has no cost, margin or discount columns, so profitability is not analysed.

---

## 1. Growth levelled off in 2018 after a strong 2017

- **Evidence:** Monthly revenue peaked at 1.17M in Nov 2017 (7,421 orders), likely linked to Black Friday, although the data does not confirm the cause. From Jan to Aug 2018, monthly revenue stayed in a band of roughly 1.0M to 1.16M. Jan to Aug 2018 revenue was about 140% higher than the same months of 2017, but month-to-month growth had flattened.
- **Recommendation:** Shift focus from acquiring volume to raising order value and repeat purchases, and plan campaigns around the November peak.

## 2. Credit cards dominate, and boleto and voucher orders are smaller

- **Evidence:** Credit cards bring 78.5% of revenue with an average order value (AOV) of 166.62. Boleto is 18.0% of revenue with an AOV of 144.69 (about 13% lower). Voucher orders average 114.93 (about 31% lower).
- **Recommendation:** Test ways to raise basket size on boleto orders, such as a free-shipping threshold or product bundles. The data cannot explain why boleto orders are smaller, so treat this as an experiment, not a conclusion.

## 3. Revenue is concentrated in a few categories and states

- **Evidence:** The top 10 categories make up about 62% of revenue. `watches_gifts` ranks second in revenue with only 5,970 items sold, about 217 per item versus about 112 per item for `bed_bath_table`. São Paulo (SP) alone is about 37% of revenue, and SP, RJ and MG together are about 62%.
- **Recommendation:** Protect and promote high-value categories such as `watches_gifts`, and treat regions outside the southeast as the main growth opportunity.

## 4. Freight takes a large share of the price in bulky categories

- **Evidence:** Freight is 29.3% of item price for `electronics`, 25.0% for `office_furniture` and 23.7% for `furniture_decor`, a large category with 727K in item sales.
- **Recommendation:** Negotiate shipping rates or use regional fulfilment for furniture and electronics, since high freight can discourage purchases.

## 5. Very few customers come back

- **Evidence:** Only 2,887 of 94,988 customers (about 3%) ordered more than once, and they generate about 5.7% of revenue. The 22,112 "Lost high-value" customers (one purchase, not recent, above-median spend) account for 5.87M, about 37% of revenue.
- **Recommendation:** Run a win-back campaign for the Lost high-value segment first. Even a small reactivation rate there is worth more than the same effort on low-value customers.

---

## RFM segment definitions

Recency is measured from the last purchase date in the data. Frequency is split 1 order vs 2+ orders, because most customers ordered only once and quartiles would be meaningless.

| Segment | Customers | Avg spend | Total revenue |
|---|---|---|---|
| New high-value | 22,845 | 261.76 | 5.98M |
| Lost high-value | 22,112 | 265.62 | 5.87M |
| Lost low-value | 24,075 | 63.88 | 1.54M |
| New low-value | 23,069 | 63.12 | 1.46M |
| Loyal / repeat | 1,580 | 314.53 | 0.50M |
| Repeat but lapsing | 1,307 | 300.89 | 0.39M |
