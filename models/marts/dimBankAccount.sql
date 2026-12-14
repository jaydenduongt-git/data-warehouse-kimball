SELECT
    MD5(CAST("bankAccountId" AS VARCHAR)) AS "bankAccountSk",
    "bankAccountId",
    "bankName",
    "maskedAccountNumber",
    "accountType",
    "description",
    "retailerId",
    "updatedDate",
    CURRENT_TIMESTAMP AS "loadedDate"
FROM {{ ref('stgBankAccounts') }}
