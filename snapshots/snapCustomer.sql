{% snapshot snapCustomer %}
{{
    config(
        target_schema='snapshots',
        unique_key='"customerCode"',
        strategy='check',
        check_cols=['customerName', 'customerGroupName', 'branchId', 'isCurrent'],
    )
}}

SELECT
    "customerCode",
    "sourceCustomerId",
    "customerName",
    "customerGroupName",
    "branchId",
    "isCurrent",
    "updatedAt"
FROM {{ ref('stgCustomers') }}

{% endsnapshot %}
