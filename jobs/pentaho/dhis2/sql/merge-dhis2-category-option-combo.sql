-- Replaces dhis2_category_option_combo from the latest categoryOptionCombos download.
-- Request fields: id, name, lastUpdated, created, code  ->  uid, name, attr1, attr2, code
-- Fail the job if the download was not the expected CSV (e.g. an HTML login page)
-- or was empty. When the check fails the subquery returns 2 rows, which makes
-- MySQL raise "Subquery returns more than 1 row" and stops the job.
set @dhis2_response_check = (select 'ok' union all
    select 'DHIS2 metadata download is empty or not the expected CSV' from dual
    where not exists (select 1 from dhis2_metadata_staging)
       or exists (select 1 from dhis2_metadata_staging
                 -- not a strict UID pattern: this server has legacy IDs such as 'SHARC DAILY'
                 where uid is null or uid = '' or char_length(uid) > 11 or uid like '<%'));

delete from dhis2_category_option_combo;

insert into dhis2_category_option_combo (uid, code, name)
select uid, nullif(code, ''), name
from   dhis2_metadata_staging;
