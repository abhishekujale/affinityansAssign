-- Rfam SQL queries for the take-home assignment
-- Connection details (read-only):
-- host: mysql-rfam-public.ebi.ac.uk
-- user: rfamro
-- port: 4497
-- database: Rfam
-- Connect with: mysql --user rfamro --host mysql-rfam-public.ebi.ac.uk --port 4497 --database Rfam

-- 2.a) How many types of tigers can be found in the taxonomy table?
-- We'll look for 'tiger' in the taxonomic string and for scientific names containing 'tigris'.
-- Query 1: count occurrences of the word 'tiger' in the taxonomy tax_string
SELECT COUNT(*) AS tiger_matches
FROM taxonomy
WHERE tax_string LIKE '%tiger%';

-- Query 2: list matching taxonomy entries (show ncbi_id and tax_string)
SELECT ncbi_id, tax_string
FROM taxonomy
WHERE tax_string LIKE '%tiger%'
ORDER BY tax_string;

-- Using the biological name for Sumatran tiger (Panthera tigris sumatrae) - find its ncbi_id
SELECT ncbi_id, tax_string
FROM taxonomy
WHERE tax_string LIKE '%Panthera tigris sumatrae%'
   OR tax_string LIKE '%Panthera tigris sondaica%'; -- note taxonomy naming may vary

-- (If running these queries against the Rfam public DB you will get the actual counts and the ncbi_id.
-- As of external NCBI data, Panthera tigris sumatrae has NCBI taxid 9695.)


-- 2.b) Columns that can be used to connect tables (join keys)
-- From the Rfam schema the following cross-table columns are commonly used:
-- rfamseq.rfamseq_acc  <-> full_region.rfamseq_acc
-- rfamseq.ncbi_id      <-> taxonomy.ncbi_id
-- family.rfam_acc      <-> full_region.rfam_acc
-- family.rfam_acc      <-> clan_membership.rfam_acc
-- clan.clan_acc        <-> clan_membership.clan_acc
-- (These are the main join keys; there are additional auxiliary tables with their own keys.)

-- 2.c) Which type of rice has the longest DNA sequence?
-- We search rfamseq rows for taxonomy entries mentioning rice (Oryza) and then take the longest sequence.
SELECT rf.rfamseq_acc, rf.length, tx.ncbi_id, tx.tax_string
FROM rfamseq rf
JOIN taxonomy tx ON rf.ncbi_id = tx.ncbi_id
WHERE tx.tax_string LIKE '%Oryza%' OR tx.tax_string LIKE '%rice%'
ORDER BY rf.length DESC
LIMIT 1;

-- 2.d) Pagination: family accession ID, family name and maximum length for families with length > 1,000,000.
-- Return the 9th page when there are 15 results per page.
-- Page size and offset
-- page = 9, page_size = 15
-- offset = (page - 1) * page_size = 120
SELECT f.rfam_acc, f.name, MAX(rf.length) AS max_length
FROM family f
JOIN full_region fr ON f.rfam_acc = fr.rfam_acc
JOIN rfamseq rf ON fr.rfamseq_acc = rf.rfamseq_acc
GROUP BY f.rfam_acc, f.name
HAVING MAX(rf.length) > 1000000
ORDER BY max_length DESC
LIMIT 15 OFFSET 120;
