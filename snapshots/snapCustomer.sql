{% snapshot snapCustomer %}
{{
    config(
        target_schema='snapshots',
        unique_key='"customerCode"',
        strategy='timestamp',
        updated_at='"updatedAt"',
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
