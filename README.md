# Blinkit Grocery Sales Analysis

An end-to-end SQLite analysis of Blinkit grocery sales. The project summarizes revenue and average sales, then compares sales across fat-content groups, outlet sizes, location tiers, product price bands, outlet types, and outlet-type/location combinations. The SQL also includes an item-category analysis by `Item_Type`.

> Built end-to-end SQL analysis of Blinkit grocery sales data — calculated 4 core KPIs, analysed performance across outlet types, locations, and product categories

## Dataset and method

- **Records:** 8,523 item–outlet records.
- **Table used:** `blinkit`.
- **Sales measure:** `Item_Outlet_Sales` (the imported table has no `Sales` column).
- **Grain:** each row is an item/outlet record. `COUNT(*)` is a record count, not a distinct-outlet count or a units-sold measure.
- **Cleanup:** inconsistent `Item_Fat_Content` labels such as `LF` and `reg` are standardized to `Low Fat` and `Regular`. Missing `Outlet_Size` values remain `NULL` and are reported separately.
- **Schema note:** the imported schema has no `Item_Rating` column, so no rating KPI or rating field is used.

The SQL uses these imported columns: `Item_Identifier`, `Item_Weight`, `Item_Fat_Content`, `Item_Visibility`, `Item_Type`, `Item_MRP`, `Outlet_Identifier`, `Outlet_Establishment_Year`, `Outlet_Size`, `Outlet_Location_Type`, `Outlet_Type`, and `Item_Outlet_Sales`.

## Core KPI snapshot

| Metric | Observed result |
| --- | ---: |
| Rows | 8,523 |
| Total items / item–outlet records | 8,523 |
| Total revenue | ₹18,591,125.41 |
| Average sales per record | ₹2,181.29 |

The item count and row count are equal because the source is analyzed at item–outlet record grain and contains no quantity column.

## Key findings

### Total revenue and fat content

Total sales across all outlets were **₹18,591,125.41**. Low Fat items contributed more sales than Regular items.

| Fat content | Item-level records | Total sales |
| --- | ---: | ---: |
| Low Fat | 5,517 | ₹11,904,094.53 |
| Regular | 3,006 | ₹6,687,030.88 |

### Outlet size

Medium outlets had the highest recorded sales total. `High` is the source's category label; it is not relabeled as Large. Missing size is shown as `NULL`.

| Outlet size | Item-level records | Total sales |
| --- | ---: | ---: |
| Medium | 2,793 | ₹7,489,718.69 |
| Small | 2,388 | ₹4,566,212.20 |
| NULL (missing) | 2,410 | ₹4,392,530.94 |
| High | 932 | ₹2,142,663.58 |

### City tier

Tier 3 had the highest total sales, while Tier 2 had the highest average sales per record.

| Location tier | Item-level records | Total sales | Average sales per record |
| --- | ---: | ---: | ---: |
| Tier 3 | 3,350 | ₹7,636,752.63 | ₹2,279.63 |
| Tier 2 | 2,785 | ₹6,472,313.71 | ₹2,323.99 |
| Tier 1 | 2,388 | ₹4,482,059.07 | ₹1,876.91 |

### MRP price range

Premium products generated the most total sales; Luxury products had the highest average sales per record.

| Price band | Item-level records | Total sales | Average sales per record |
| --- | ---: | ---: | ---: |
| Premium (100–200) | 4,644 | ₹10,805,874.74 | ₹2,326.85 |
| Luxury (200+) | 1,440 | ₹5,297,500.29 | ₹3,678.82 |
| Mid (50–100) | 1,682 | ₹2,021,677.73 | ₹1,201.95 |
| Budget (under 50) | 757 | ₹466,072.65 | ₹615.68 |

### Outlet type

Supermarket Type1 contributed the highest total sales. Supermarket Type3 had the highest average sales per record.

| Outlet type | Item-level records | Total sales | Average sales per record |
| --- | ---: | ---: | ---: |
| Supermarket Type1 | 5,577 | ₹12,917,342.26 | ₹2,316.18 |
| Supermarket Type3 | 935 | ₹3,453,926.05 | ₹3,694.04 |
| Supermarket Type2 | 928 | ₹1,851,822.83 | ₹1,995.50 |
| Grocery Store | 1,083 | ₹368,034.27 | ₹339.83 |

### Outlet type and location combination

The top sales combination was Supermarket Type1 in Tier 2. Counts below are item-level records, not distinct outlets.

| Outlet type | Location tier | Item-level records | Total sales | Average sales per record |
| --- | --- | ---: | ---: | ---: |
| Supermarket Type1 | Tier 2 | 2,785 | ₹6,472,313.71 | ₹2,323.99 |
| Supermarket Type1 | Tier 1 | 1,860 | ₹4,302,364.98 | ₹2,313.10 |
| Supermarket Type3 | Tier 3 | 935 | ₹3,453,926.05 | ₹3,694.04 |
| Supermarket Type1 | Tier 3 | 932 | ₹2,142,663.58 | ₹2,299.00 |
| Supermarket Type2 | Tier 3 | 928 | ₹1,851,822.83 | ₹1,995.50 |
| Grocery Store | Tier 3 | 555 | ₹188,340.17 | ₹339.35 |
| Grocery Store | Tier 1 | 528 | ₹179,694.09 | ₹340.33 |

## Notes on interpretation

These results compare sales, not profit: the imported schema does not include costs or margins. The SQL file includes Q3, which groups item-level record counts, total sales, and average sales by `Item_Type`; run it against the imported table to see the category-level output.

The Q6 SQL result screenshot shows Premium sales of ₹10,805,874.74, which makes the four price-band totals sum to overall revenue. A prose summary in the referenced conversation says ₹10,858,574.74; that value would make the price-band totals exceed overall revenue by ₹52,700. This report uses the query screenshot value.

## Files

- `blinkit_analysis.sql` — table setup note, data cleanup, KPI query, data checks, and Q1–Q7 analysis queries.
- `findings.md` — five concise business findings.
