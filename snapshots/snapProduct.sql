{% snapshot snapProduct %}
{{
    config(
        target_schema='snapshots',
        unique_key='"productId"',
        strategy='timestamp',
        updated_at='"updatedDate"',
    )
}}

SELECT
    "productId",
    "productCode",
    "productName",
    "categoryId",
    "categoryName",
    "basePriceVnd",
    "priceVnd",
    "isActive",
    "updatedDate"
FROM {{ ref('stgProducts') }}

{% endsnapshot %}
