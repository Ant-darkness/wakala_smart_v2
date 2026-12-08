
from pathlib import Path

# ============================================================
# WAKALA SMART - DEVELOPER DASHBOARD TREE GENERATOR
# Target: developer_dashboard/lib/
# Safe: Does not overwrite existing files.
# ============================================================


def find_project_root():
    current = Path(__file__).resolve().parent

    for folder in [current, *current.parents]:
        if (
            (folder / "wakala_app").is_dir()
            or (folder / "developer_dashboard").is_dir()
            or folder.name == "wakala_smart"
        ):
            return folder

    return current


PROJECT_ROOT = find_project_root()
DASH_DIR = PROJECT_ROOT / "developer_dashboard" / "lib"

FILES = """
main.dart

core/config/admin_config.dart
core/constants/admin_colors.dart
core/constants/admin_constants.dart
core/errors/admin_exceptions.dart
core/network/admin_api_client.dart
core/network/admin_api_contract.dart
core/network/admin_session_store.dart
core/router/admin_router.dart
core/router/admin_route_guards.dart
core/router/admin_route_names.dart
core/theme/admin_theme.dart
core/widgets/admin_scaffold.dart
core/widgets/admin_sidebar.dart
core/widgets/admin_data_table.dart
core/widgets/admin_kpi_card.dart

features/admin_auth/application/admin_auth_controller.dart
features/admin_auth/data/datasources/admin_auth_remote_datasource.dart
features/admin_auth/data/models/admin_user_model.dart
features/admin_auth/data/repositories/admin_auth_repository_impl.dart
features/admin_auth/domain/entities/admin_user.dart
features/admin_auth/domain/repositories/admin_auth_repository.dart
features/admin_auth/presentation/pages/admin_login_page.dart

features/platform_overview/application/overview_controller.dart
features/platform_overview/data/datasources/overview_remote_datasource.dart
features/platform_overview/data/models/platform_stats_model.dart
features/platform_overview/data/repositories/overview_repository_impl.dart
features/platform_overview/domain/entities/platform_stats.dart
features/platform_overview/domain/repositories/overview_repository.dart
features/platform_overview/presentation/pages/platform_overview_page.dart

features/tenants_management/application/tenants_controller.dart
features/tenants_management/data/datasources/tenants_remote_datasource.dart
features/tenants_management/data/models/tenant_record_model.dart
features/tenants_management/data/repositories/tenants_repository_impl.dart
features/tenants_management/domain/entities/tenant_record.dart
features/tenants_management/domain/repositories/tenants_repository.dart
features/tenants_management/presentation/pages/tenants_list_page.dart
features/tenants_management/presentation/pages/tenant_details_page.dart
features/tenants_management/presentation/pages/kyc_override_dialog.dart

features/subscriptions/application/subscriptions_controller.dart
features/subscriptions/data/datasources/subscriptions_remote_datasource.dart
features/subscriptions/data/models/subscription_plan_model.dart
features/subscriptions/data/repositories/subscriptions_repository_impl.dart
features/subscriptions/domain/entities/subscription_plan.dart
features/subscriptions/domain/repositories/subscriptions_repository.dart
features/subscriptions/presentation/pages/subscriptions_page.dart

features/notices_management/application/admin_notices_controller.dart
features/notices_management/data/datasources/admin_notices_remote_datasource.dart
features/notices_management/data/models/admin_notice_model.dart
features/notices_management/data/repositories/admin_notices_repository_impl.dart
features/notices_management/domain/entities/admin_notice.dart
features/notices_management/domain/repositories/admin_notices_repository.dart
features/notices_management/presentation/pages/admin_notices_page.dart
features/notices_management/presentation/pages/create_admin_notice_page.dart

features/sms_rules_admin/application/sms_rules_controller.dart
features/sms_rules_admin/data/datasources/sms_rules_remote_datasource.dart
features/sms_rules_admin/data/models/sms_regex_rule_model.dart
features/sms_rules_admin/data/repositories/sms_rules_repository_impl.dart
features/sms_rules_admin/domain/entities/sms_regex_rule.dart
features/sms_rules_admin/domain/repositories/sms_rules_repository.dart
features/sms_rules_admin/presentation/pages/sms_rules_page.dart

features/audit_logs/application/audit_logs_controller.dart
features/audit_logs/data/datasources/audit_logs_remote_datasource.dart
features/audit_logs/data/models/audit_log_entry_model.dart
features/audit_logs/data/repositories/audit_logs_repository_impl.dart
features/audit_logs/domain/entities/audit_log_entry.dart
features/audit_logs/domain/repositories/audit_logs_repository.dart
features/audit_logs/presentation/pages/audit_logs_page.dart
""".split()


def generate_dashboard_tree():
    created = 0
    existing = 0

    DASH_DIR.mkdir(parents=True, exist_ok=True)

    for relative_path in FILES:
        file_path = (DASH_DIR / relative_path).resolve()

        # Security: prevent paths outside developer_dashboard/lib.
        if not file_path.is_relative_to(DASH_DIR.resolve()):
            raise ValueError(
                f"Invalid file path: {relative_path}"
            )

        file_path.parent.mkdir(
            parents=True,
            exist_ok=True
        )

        if file_path.exists():
            existing += 1
        else:
            file_path.touch()
            created += 1

    print("\n========================================")
    print(" DEVELOPER DASHBOARD STRUCTURE CREATED")
    print("========================================")
    print(f"Project root : {PROJECT_ROOT}")
    print(f"Target       : {DASH_DIR}")
    print(f"Total files  : {len(FILES)}")
    print(f"Created      : {created}")
    print(f"Existing     : {existing}")
    print("Status       : SUCCESS")
    print("========================================\n")


if __name__ == "__main__":
    generate_dashboard_tree()
