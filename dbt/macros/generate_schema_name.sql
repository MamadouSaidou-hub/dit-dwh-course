{#
    Override dbt's default schema naming so a model's +schema value
    is used as-is (e.g. "staging") instead of being prefixed with the
    target schema (which would give "dwh_staging"). Falls back to the
    target schema when no +schema is configured on a model.
#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
