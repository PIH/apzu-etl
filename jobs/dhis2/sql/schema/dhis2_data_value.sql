-- All DHIS2 aggregate data values pulled so far. Kept across runs and updated
-- incrementally; one row per DHIS2 data value key.
create table if not exists dhis2_data_value (
    data_element_uid           varchar(11) not null,
    period                     varchar(20) not null,
    org_unit_uid               varchar(11) not null,
    category_option_combo_uid  varchar(11) not null,
    attribute_option_combo_uid varchar(11) not null,
    value                      text,
    stored_by                  varchar(255),
    last_updated               datetime,
    comment                    text,
    followup                   boolean,
    loaded_at                  timestamp   not null default current_timestamp on update current_timestamp,
    primary key (data_element_uid, period, org_unit_uid, category_option_combo_uid, attribute_option_combo_uid),
    key dhis2_data_value_org_unit_period (org_unit_uid, period)
) default charset=utf8mb4;
