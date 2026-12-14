{% snapshot snapProduct %}
{{
    config(
        target_schema='snapshots',
        unique_key='"productId"',
        strategy='timestamp',
        updated_at='"updatedAt"',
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
    "updatedAt"
FROM {{ ref('stgProducts') }}

{% endsnapshot %}
