{% snapshot snapProduct %}
{{
    config(
        target_schema='snapshots',
        unique_key='"productId"',
        strategy='check',
        check_cols=['productName', 'categoryId', 'categoryName', 'basePriceVnd', 'priceVnd', 'isActive'],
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
