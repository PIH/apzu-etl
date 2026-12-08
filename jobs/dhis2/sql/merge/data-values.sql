-- Merges the latest /api/dataValueSets.csv download (dhis2_data_value_staging)
-- into dhis2_data_value, then moves this request's watermark forward.
-- Parameter: ${request} - the request name from dhis2/refresh-mysql.yml

-- Fail the job if the download was not a data value CSV (e.g. an HTML login page).
-- An empty download is fine: it means nothing changed since the last run.
-- When the check fails the subquery returns 2 rows, which makes MySQL raise
-- "Subquery returns more than 1 row" and stops the job.
set @dhis2_response_check = (select 'ok' union all
    select 'DHIS2 data value download is not the expected CSV' from dual
    where exists (select 1 from dhis2_data_value_staging
                  where data_element is null or char_length(data_element) > 11 or data_element like '<%'));

insert into dhis2_data_value
       (data_element_uid, period, org_unit_uid, category_option_combo_uid, attribute_option_combo_uid,
        value, stored_by, last_updated, comment, followup)
select  data_element, period, org_unit, category_option_combo, attribute_option_combo,
        value,
        stored_by,
        -- DHIS2 sends e.g. 2025-03-04T10:11:12.345+0000; stored as given (the server's time zone)
        str_to_date(left(replace(last_updated, 'T', ' '), 19), '%Y-%m-%d %H:%i:%s'),
        comment,
        followup = 'true'
from    dhis2_data_value_staging
where   coalesce(deleted, 'false') <> 'true'
on duplicate key update
        value        = values(value),
        stored_by    = values(stored_by),
        last_updated = values(last_updated),
        comment      = values(comment),
        followup     = values(followup);

-- Values deleted in DHIS2 since the last pull (requested with includeDeleted=true)
delete  d
from    dhis2_data_value d
join    dhis2_data_value_staging s
          on  d.data_element_uid           = s.data_element
          and d.period                     = s.period
          and d.org_unit_uid               = s.org_unit
          and d.category_option_combo_uid  = s.category_option_combo
          and d.attribute_option_combo_uid = s.attribute_option_combo
where   s.deleted = 'true';

-- Next run asks DHIS2 only for values changed since yesterday. The one-day
-- overlap is harmless because the insert above is an upsert.
replace into dhis2_etl_watermark (request_name, last_success_at)
values ('${request}', now() - interval 1 day);
