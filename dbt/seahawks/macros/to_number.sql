{% macro to_number(column_name, data_type='int') -%}
    try_cast(nullif(regexp_replace({{ column_name }}, '[^0-9.-]', ''), '') as {{ data_type }})
{%- endmacro %}