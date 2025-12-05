Example outputs and notes

- The OLX scraper is heuristic-based. OLX often serves content dynamically or blocks automated requests. If you run the scraper and get no results, use Playwright/Selenium to load the page with JS enabled.
- The SQL queries are ready to run on the Rfam public MySQL database. They include comments and explanation.
- The NAV extraction shell script detects the delimiter and writes a TSV with two columns: Scheme Name and Net Asset Value.

