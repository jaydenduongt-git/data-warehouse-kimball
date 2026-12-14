{% snapshot snapCustomer %}
{{
    config(
        target_schema='snapshots',
        unique_key='"customerCode"',
        strategy='timestamp',
        updated_at='"updatedDate"',
    )
}}

SELECT
    "customerCode",
    "sourceCustomerId",
    "customerName",
    "customerGroupName",
    "branchId",
    "isCurrent",
    "updatedDate"
FROM {{ ref('stgCustomers') }}

{% endsnapshot %}
