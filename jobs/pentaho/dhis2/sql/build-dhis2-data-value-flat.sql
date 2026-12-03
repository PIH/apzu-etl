-- Rebuilds dhis2_data_value_flat: one row per DHIS2 data value with names,
-- org unit hierarchy and period dates resolved, for reporting and SQL Server.

drop table if exists dhis2_data_value_flat;

create table dhis2_data_value_flat (
    org_unit_uid               varchar(11),
    org_unit_name              varchar(500),
    org_unit_level             int,
    ou_level_2_name            varchar(500),
    ou_level_3_name            varchar(500),
    data_element_uid           varchar(11),
    data_element_name          varchar(500),
    category_option_combo_uid  varchar(11),
    category_option_combo_name varchar(500),
    attribute_option_combo_uid varchar(11),
    attribute_option_combo_name varchar(500),
    period                     varchar(20),
    period_type                varchar(20),
    period_start               date,
    period_end                 date,
    value                      text,
    value_numeric              decimal(19,4),
    stored_by                  varchar(255),
    last_updated               datetime,
    key dhis2_flat_period (period_start),
    key dhis2_flat_org_unit (org_unit_uid)
) default charset=utf8mb4;

insert into dhis2_data_value_flat
select  v.org_unit_uid,
        ou.name,
        ou.level,
        l2.name,
        l3.name,
        v.data_element_uid,
        de.name,
        v.category_option_combo_uid,
        coc.name,
        v.attribute_option_combo_uid,
        aoc.name,
        v.period,
        p.period_type,
        p.period_start,
        case p.period_type
            when 'Monthly'   then last_day(p.period_start)
            when 'Quarterly' then date_sub(date_add(p.period_start, interval 3 month), interval 1 day)
            when 'Yearly'    then date_sub(date_add(p.period_start, interval 1 year), interval 1 day)
        end,
        v.value,
        case when v.value regexp '^-?[0-9]+(\\.[0-9]+)?$' then cast(v.value as decimal(19,4)) end,
        v.stored_by,
        v.last_updated
from    dhis2_data_value v
join    (
          -- Period type and start date parsed from the DHIS2 ISO period. Weekly,
          -- financial-year and other period types keep a null start/end date.
          select  period,
                  case when period regexp '^[0-9]{6}$'      then 'Monthly'
                       when period regexp '^[0-9]{4}Q[1-4]$' then 'Quarterly'
                       when period regexp '^[0-9]{4}$'      then 'Yearly'
                       when period regexp '^[0-9]{4}W[0-9]+$' then 'Weekly'
                       else 'Other' end as period_type,
                  case when period regexp '^[0-9]{6}$'
                         then str_to_date(concat(period, '01'), '%Y%m%d')
                       when period regexp '^[0-9]{4}Q[1-4]$'
                         then date_add(makedate(left(period, 4), 1), interval (right(period, 1) - 1) * 3 month)
                       when period regexp '^[0-9]{4}$'
                         then makedate(period, 1)
                  end as period_start
          from    (select distinct period from dhis2_data_value) dp
        ) p on p.period = v.period
left join dhis2_org_unit ou on ou.uid = v.org_unit_uid
left join dhis2_org_unit l2 on ou.level >= 2 and l2.uid = substring_index(substring_index(ou.path, '/', 3), '/', -1)
left join dhis2_org_unit l3 on ou.level >= 3 and l3.uid = substring_index(substring_index(ou.path, '/', 4), '/', -1)
left join dhis2_data_element de on de.uid = v.data_element_uid
left join dhis2_category_option_combo coc on coc.uid = v.category_option_combo_uid
left join dhis2_category_option_combo aoc on aoc.uid = v.attribute_option_combo_uid;
