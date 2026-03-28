#!/usr/bin/env bash
aws --endpoint-url=http://localhost:4566 secretsmanager create-secret --name bank-ms-customer-secret --description "Secret for ms-customer postgres" --secret-string "file://customer-postgres.json"
aws --endpoint-url=http://localhost:4566 secretsmanager create-secret --name bank-ms-customer-rabbit-secret --description "Secret for ms-customer rabbit" --secret-string "file://customer-rabbit.json"
aws --endpoint-url=http://localhost:4566 secretsmanager create-secret --name bank-ms-transaction-secret --description "Secret for ms-transaction postgres" --secret-string "file://transaction-postgres.json"
aws --endpoint-url=http://localhost:4566 secretsmanager list-secrets

