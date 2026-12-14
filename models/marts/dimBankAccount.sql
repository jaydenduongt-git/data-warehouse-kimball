SELECT
    MD5(CAST("bankAccountId" AS VARCHAR)) AS "bankAccountSk",
    "bankAccountId",
    "bankName",
    "maskedAccountNumber",
    "accountType",
    "description",
    "retailerId",
    "updatedAt",
    CURRENT_TIMESTAMP AS "loadedAt"
FROM {{ ref('stgBankAccounts') }}
