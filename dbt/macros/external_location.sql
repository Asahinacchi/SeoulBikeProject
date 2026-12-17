{% macro external_location(relation, config) %}
    {% set tags = config.get('tags', []) %}
    {% set dataset_slug = var('dataset_slug', 'seoul_bike') %}
    {% set source_ingested_on = var('source_ingested_on') %}

    {% set partition_path =
        dataset_slug ~ '/source_ingested_on='
        ~ source_ingested_on ~ '/'
    %}

    {% if 'quarantine' in tags %}
        {{ return(
            's3://staging/' ~ partition_path ~ 'quarantine.parquet'
        ) }}

    {% elif 'staging' in tags %}
        {{ return(
            's3://staging/' ~ partition_path ~ 'staging.parquet'
        ) }}

    {% elif 'mart' in tags %}
        {{ return(
            's3://mart/' ~ partition_path
            ~ relation.identifier ~ '.parquet'
        ) }}

    {% else %}
        {{ exceptions.raise_compiler_error(
            'External dbt model must have staging, quarantine or mart tag.'
        ) }}
    {% endif %}
{% endmacro %}
