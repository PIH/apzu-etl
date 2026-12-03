-- Replaces dhis2_data_element from the latest dataElements download.
-- Request fields: id, name, valueType, domainType, code  ->  uid, name, attr1, attr2, code
-- Fail the job if the download was not the expected CSV (e.g. an HTML login page)
-- or was empty. When the check fails the subquery returns 2 rows, which makes
-- MySQL raise "Subquery returns more than 1 row" and stops the job.
set @dhis2_response_check = (select 'ok' union all
    select 'DHIS2 metadata download is empty or not the expected CSV' from dual
    where not exists (select 1 from dhis2_metadata_staging)
       or exists (select 1 from dhis2_metadata_staging
                 -- not a strict UID pattern: this server has legacy IDs such as 'SHARC DAILY'
                 where uid is null or uid = '' or char_length(uid) > 11 or uid like '<%'));

delete from dhis2_data_element;

insert into dhis2_data_element (uid, code, name, value_type, domain_type)
select uid, nullif(code, ''), name, attr1, attr2
from   dhis2_metadata_staging;
