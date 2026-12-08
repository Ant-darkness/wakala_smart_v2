from pathlib import Path

BACK_DIR = Path("backend")

MODULES = [
    "auth",
    "tenants",
    "accounts",
    "operational_lines",
    "transactions",
    "sms_ingestion",
    "capital",
    "floats",
    "expenses",
    "debtors",
    "returns",
    "lipa_fees",
    "commissions",
    "approvals",
    "daily_registers",
    "analytics",
    "exports",
    "notifications",
    "ledger",
    "audit",
    "subscriptions",
    "platform_admin",
]

FILES = [
    "requirements.txt",
    ".env.example",
    "alembic.ini",
    "alembic/env.py",
    "alembic/script.py.mako",
    "alembic/versions/.gitkeep",
    "app/__init__.py",
    "app/main.py",
    "app/core/__init__.py",
    "app/core/config.py",
    "app/core/security.py",
    "app/core/dependencies.py",
    "app/core/exceptions.py",
    "app/core/email_service.py",
    "app/db/__init__.py",
    "app/db/base.py",
    "app/db/session.py",
    "app/shared/__init__.py",
    "app/shared/api_contract.py",
    "app/shared/pagination.py",
    "app/shared/filters.py",
    "app/workers/__init__.py",
    "app/workers/grace_period_worker.py",
    "app/workers/alert_dispatcher.py",
    "app/api/__init__.py",
    "app/api/v1/__init__.py",
    "app/api/v1/router.py",
    # 8 Dedicated SMS Parsers
    "app/modules/sms_ingestion/parsers/__init__.py",
    "app/modules/sms_ingestion/parsers/base_parser.py",
    "app/modules/sms_ingestion/parsers/mpesa_standard.py",
    "app/modules/sms_ingestion/parsers/mpesa_lipa.py",
    "app/modules/sms_ingestion/parsers/mixx_yas_standard.py",
    "app/modules/sms_ingestion/parsers/mixx_yas_lipa.py",
    "app/modules/sms_ingestion/parsers/airtel_standard.py",
    "app/modules/sms_ingestion/parsers/airtel_lipa.py",
    "app/modules/sms_ingestion/parsers/halopesa_standard.py",
    "app/modules/sms_ingestion/parsers/halopesa_lipa.py",
    "app/modules/sms_ingestion/parsers/registry.py",
]

for mod in MODULES:
    for fname in ["__init__.py", "models.py", "schemas.py", "service.py", "router.py"]:
        FILES.append(f"app/modules/{mod}/{fname}")

created = 0
for rel_path in FILES:
    full_path = BACK_DIR / rel_path
    full_path.parent.mkdir(parents=True, exist_ok=True)
    if not full_path.exists():
        full_path.touch()
        created += 1

print(f"backend/: {len(FILES)} paths verified, {created} empty files created.")
