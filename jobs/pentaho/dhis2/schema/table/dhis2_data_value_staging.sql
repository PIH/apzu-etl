-- Landing table for one /api/dataValueSets.csv download. Columns follow the
-- DHIS2 CSV export column order. Truncated on each import.
create table if not exists dhis2_data_value_staging (
    data_element           varchar(50),
    period                 varchar(50),
    org_unit               varchar(50),
    category_option_combo  varchar(50),
    attribute_option_combo varchar(50),
    value                  text,
    stored_by              varchar(255),
    last_updated           varchar(50),
    comment                text,
    followup               varchar(10),
    deleted                varchar(10)
) default charset=utf8mb4;
