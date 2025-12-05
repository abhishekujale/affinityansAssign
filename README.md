# Affinity Answers - Take-Home Submission

This repository contains solutions to the Affinity Answers take-home tasks (OLX scraping, Rfam SQL queries, and AMFI NAV parsing). Files included:

- `olx_scraper.py` - Python script to scrape OLX search results (title, description, price) and print a table.
- `rfam_queries.sql` - SQL queries and answers for the Rfam database questions.
- `nav_extract.sh` - Shell script to parse the AMFI `NAVAll.txt` and create a TSV of Scheme Name and Net Asset Value.
- `examples/` - example outputs and usage notes.

**How to use**

1. Clone this repo locally (or download the zip from the link provided in the submission).
2. For the Python scraper, create a virtualenv and install dependencies:
```
python3 -m venv venv
source venv/bin/activate
pip install requests beautifulsoup4 pandas tabulate
```
3. Run the scraper:
```
python3 olx_scraper.py
```
Notes: OLX may block automated requests. The script uses a browser-like User-Agent and retries. If OLX serves content via JavaScript, run the `olx_scraper_selenium.py` variant (not included) or use Playwright/Selenium to render the page.

4. For SQL queries, connect to the public Rfam database (see `rfam_queries.sql`) and run the queries provided.

5. For the NAV extraction script, make the script executable and run:
```
chmod +x nav_extract.sh
./nav_extract.sh /path/to/NAVAll.txt output.tsv
```

---
Prepared by: Abhishek Datta Ujale
