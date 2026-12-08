
from pathlib import Path

# ============================================================
# WAKALA APP - LIBRARY STRUCTURE GENERATOR
# Automatically locates wakala_app/lib
# Creates missing folders and files without overwriting data.
# ============================================================


def find_lib_directory():
    current = Path.cwd().resolve()

    candidates = []

    for folder in [current, *current.parents]:
        candidates.extend([
            folder / "wakala_app" / "lib",
            folder / "wakala_smart" / "wakala_app" / "lib",
        ])

        if folder.name == "wakala_app":
            candidates.append(folder / "lib")

    # Prefer an existing project directory.
    for candidate in candidates:
        if candidate.is_dir():
            return candidate

    # If not found, create the expected project location.
    if current.name == "wakala_smart":
        return current / "wakala_app" / "lib"

    return current / "wakala_app" / "lib"


LIB_DIR = find_lib_directory()

FILES = """
main.dart
l10n/app_en.arb
l10n/app_sw.arb
l10n/l10n.dart

core/config/app_config.dart


core/constants/app_assets.dart
core/constants/app_colors.dart
core/constants/app_constants.dart
core/constants/app_dimensions.dart
core/database/app_database.dart
core/database/database_cleanup_service.dart
core/database/tables/local_tables.dart
core/database/daos/accounts_dao.dart
core/database/daos/operational_lines_dao.dart
core/database/daos/transactions_dao.dart
core/database/daos/sync_outbox_dao.dart
core/database/daos/expenses_dao.dart
core/database/daos/debtors_dao.dart
core/database/daos/daily_registers_dao.dart
core/errors/app_exceptions.dart
core/errors/failure.dart
core/network/api_client.dart
core/network/api_contract.dart
core/network/api_endpoints.dart
core/network/network_info.dart
core/network/secure_session_store.dart
core/router/app_router.dart
core/router/route_guards.dart
core/router/route_names.dart
core/theme/app_theme.dart
core/theme/app_theme_mode.dart
core/theme/dark_theme.dart
core/theme/light_theme.dart
core/theme/network_theme.dart
core/theme/theme_controller.dart
core/utils/date_time_utils.dart
core/utils/date_utils.dart
core/utils/formatters.dart
core/utils/money_utils.dart
core/utils/validators.dart
core/widgets/app_button.dart
core/widgets/app_dialog.dart
core/widgets/app_empty_view.dart
core/widgets/app_error_view.dart
core/widgets/app_loading.dart
core/widgets/app_text_field.dart
core/widgets/security_token_dialog.dart
core/widgets/universal_filter_sheet.dart

### ========AUTH================

features/auth/application/auth_controller.dart
features/auth/application/login_controller.dart
features/auth/application/registration_controller.dart
features/auth/application/totp_controller.dart
features/auth/data/datasources/auth_local_datasource.dart
features/auth/data/datasources/auth_remote_datasource.dart
features/auth/data/models/auth_user_model.dart
features/auth/data/models/login_request_model.dart
features/auth/data/models/register_request_model.dart
features/auth/data/models/totp_setup_model.dart
features/auth/data/repositories/auth_repository_impl.dart
features/auth/domain/entities/auth_tokens.dart
features/auth/domain/entities/auth_user.dart
features/auth/domain/entities/user_role.dart
features/auth/domain/repositories/auth_repository.dart
features/auth/presentation/pages/account_type_selection_page.dart
features/auth/presentation/pages/forgot_password_page.dart
features/auth/presentation/pages/login_page.dart
features/auth/presentation/pages/otp_verification_page.dart
features/auth/presentation/pages/registration_page.dart
features/auth/presentation/pages/totp_setup_page.dart
features/auth/presentation/widgets/account_type_card.dart
features/auth/presentation/widgets/login_form.dart
features/auth/presentation/widgets/oauth_buttons.dart
features/auth/presentation/widgets/password_field.dart
features/auth/presentation/widgets/registration_form.dart

### ========ONBOARDING================

features/onboarding/application/onboarding_controller.dart
features/onboarding/data/datasources/onboarding_remote_datasource.dart
features/onboarding/data/models/profile_setup_model.dart
features/onboarding/data/repositories/onboarding_repository_impl.dart
features/onboarding/domain/entities/onboarding_profile.dart
features/onboarding/domain/repositories/onboarding_repository.dart
features/onboarding/presentation/pages/profile_setup_page.dart
features/onboarding/presentation/pages/security_token_reveal_page.dart
features/onboarding/presentation/widgets/operator_setup_tile.dart


### ========APP_SHELL================

features/app_shell/presentation/pages/app_shell_page.dart
features/app_shell/presentation/widgets/account_switcher.dart
features/app_shell/presentation/widgets/app_drawer.dart
features/app_shell/presentation/widgets/app_top_bar.dart
features/app_shell/presentation/widgets/drawer_menu_item.dart

### ========ACCOUNTS================

features/accounts/application/accounts_controller.dart
features/accounts/data/datasources/accounts_remote_datasource.dart
features/accounts/data/models/account_balance_model.dart
features/accounts/data/models/financial_account_model.dart
features/accounts/data/repositories/accounts_repository_impl.dart
features/accounts/domain/entities/account_balance.dart
features/accounts/domain/entities/account_type.dart
features/accounts/domain/entities/financial_account.dart
features/accounts/domain/repositories/accounts_repository.dart
features/accounts/presentation/pages/accounts_page.dart
features/accounts/presentation/pages/account_details_page.dart
features/accounts/presentation/widgets/account_balance_card.dart
features/accounts/presentation/widgets/account_list_tile.dart


### ========OPERATIONAL_LINES================

features/operational_lines/application/operational_lines_controller.dart
features/operational_lines/data/datasources/operational_lines_remote_datasource.dart
features/operational_lines/data/models/operational_line_model.dart
features/operational_lines/data/repositories/operational_lines_repository_impl.dart
features/operational_lines/domain/entities/operational_line.dart
features/operational_lines/domain/repositories/operational_lines_repository.dart
features/operational_lines/presentation/pages/operational_lines_page.dart
features/operational_lines/presentation/pages/add_operational_line_page.dart
features/operational_lines/presentation/widgets/operational_line_card.dart


### ========AGENTS================

features/agents/application/agents_controller.dart
features/agents/application/agent_creation_controller.dart
features/agents/data/datasources/agents_remote_datasource.dart
features/agents/data/models/agent_account_summary_model.dart
features/agents/data/models/managed_agent_model.dart
features/agents/data/repositories/agents_repository_impl.dart
features/agents/domain/entities/agent_account_summary.dart
features/agents/domain/entities/managed_agent.dart
features/agents/domain/repositories/agents_repository.dart
features/agents/presentation/pages/agents_list_page.dart
features/agents/presentation/pages/agent_details_page.dart
features/agents/presentation/pages/agent_performance_page.dart
features/agents/presentation/pages/create_agent_page.dart
features/agents/presentation/widgets/agent_list_tile.dart
features/agents/presentation/widgets/agent_status_badge.dart
features/agents/presentation/widgets/agent_summary_card.dart


### ========APPROVALS================

features/approvals/application/approvals_controller.dart
features/approvals/data/datasources/approvals_remote_datasource.dart
features/approvals/data/models/approval_request_model.dart
features/approvals/data/repositories/approvals_repository_impl.dart
features/approvals/domain/entities/approval_request.dart
features/approvals/domain/repositories/approvals_repository.dart
features/approvals/presentation/pages/approvals_page.dart
features/approvals/presentation/widgets/approval_request_card.dart

### ========CAPITAL================

features/capital/application/capital_controller.dart
features/capital/application/lipa_fees_controller.dart
features/capital/data/datasources/capital_remote_datasource.dart
features/capital/data/models/capital_movement_model.dart
features/capital/data/models/lipa_fee_rule_model.dart
features/capital/data/models/master_capital_model.dart
features/capital/data/repositories/capital_repository_impl.dart
features/capital/domain/entities/capital_injection.dart
features/capital/domain/entities/capital_movement.dart
features/capital/domain/entities/lipa_fee_rule.dart
features/capital/domain/entities/master_capital.dart
features/capital/domain/repositories/capital_repository.dart
features/capital/presentation/pages/capital_injection_page.dart
features/capital/presentation/pages/capital_page.dart
features/capital/presentation/pages/cash_on_hand_threshold_page.dart
features/capital/presentation/pages/edit_floats_page.dart
features/capital/presentation/pages/edit_master_capital_page.dart
features/capital/presentation/pages/float_shift_page.dart
features/capital/presentation/pages/lipa_fee_calculator_page.dart
features/capital/presentation/widgets/capital_breakdown_card.dart
features/capital/presentation/widgets/capital_movement_tile.dart


### ========DASHBOARD================
features/dashboard/application/dashboard_controller.dart
features/dashboard/data/datasources/dashboard_remote_datasource.dart
features/dashboard/data/models/dashboard_summary_model.dart
features/dashboard/data/models/network_summary_model.dart
features/dashboard/data/models/recent_activity_model.dart
features/dashboard/data/repositories/dashboard_repository_impl.dart
features/dashboard/domain/entities/dashboard_summary.dart
features/dashboard/domain/entities/network_summary.dart
features/dashboard/domain/entities/recent_activity.dart
features/dashboard/domain/repositories/dashboard_repository.dart
features/dashboard/presentation/pages/dashboard_page.dart
features/dashboard/presentation/pages/network_drilldown_page.dart
features/dashboard/presentation/widgets/capital_summary_card.dart
features/dashboard/presentation/widgets/debt_summary_card.dart
features/dashboard/presentation/widgets/network_summary_card.dart
features/dashboard/presentation/widgets/profit_summary_card.dart
features/dashboard/presentation/widgets/recent_activity_list.dart
features/dashboard/presentation/widgets/transaction_count_card.dart


### ========NETWORKS================
features/networks/application/networks_controller.dart
features/networks/data/datasources/networks_remote_datasource.dart
features/networks/data/models/mobile_network_model.dart
features/networks/data/models/network_float_model.dart
features/networks/data/repositories/networks_repository_impl.dart
features/networks/domain/entities/mobile_network.dart
features/networks/domain/entities/network_float.dart
features/networks/domain/repositories/networks_repository.dart
features/networks/presentation/pages/network_details_page.dart
features/networks/presentation/pages/networks_page.dart
features/networks/presentation/widgets/network_card.dart
features/networks/presentation/widgets/network_float_card.dart


### ========TRANSACTIONS================

features/transactions/application/transactions_controller.dart
features/transactions/application/sms_ingestion_controller.dart
features/transactions/data/datasources/transaction_outbox_local_datasource.dart
features/transactions/data/datasources/transactions_remote_datasource.dart
features/transactions/data/models/sms_rule_model.dart
features/transactions/data/models/transaction_model.dart
features/transactions/data/parsers/base_sms_parser.dart
features/transactions/data/parsers/mpesa_standard_parser.dart
features/transactions/data/parsers/mpesa_lipa_parser.dart
features/transactions/data/parsers/mixx_yas_standard_parser.dart
features/transactions/data/parsers/mixx_yas_lipa_parser.dart
features/transactions/data/parsers/airtel_standard_parser.dart
features/transactions/data/parsers/airtel_lipa_parser.dart
features/transactions/data/parsers/halopesa_standard_parser.dart
features/transactions/data/parsers/halopesa_lipa_parser.dart
features/transactions/data/parsers/sms_parser_registry.dart
features/transactions/data/repositories/transactions_repository_impl.dart
features/transactions/domain/entities/transaction.dart
features/transactions/domain/entities/transaction_sync_summary.dart
features/transactions/domain/repositories/transactions_repository.dart
features/transactions/presentation/pages/record_transaction_page.dart
features/transactions/presentation/pages/returned_transactions_page.dart
features/transactions/presentation/pages/transactions_list_page.dart
features/transactions/presentation/widgets/grace_window_card.dart
features/transactions/presentation/widgets/transaction_tile.dart



### ========DEBTS================

features/debts/application/debts_controller.dart
features/debts/data/datasources/debts_remote_datasource.dart
features/debts/data/models/debt_model.dart
features/debts/data/models/debt_repayment_model.dart
features/debts/data/repositories/debts_repository_impl.dart
features/debts/domain/entities/debt.dart
features/debts/domain/entities/debt_repayment.dart
features/debts/domain/entities/debtor.dart
features/debts/domain/repositories/debts_repository.dart
features/debts/presentation/pages/debts_page.dart
features/debts/presentation/pages/late_debt_labelling_page.dart
features/debts/presentation/widgets/debtor_tile.dart


### ========EXPENSES================

features/expenses/application/expenses_controller.dart
features/expenses/data/datasources/expenses_remote_datasource.dart
features/expenses/data/models/expense_model.dart
features/expenses/data/repositories/expenses_repository_impl.dart
features/expenses/domain/entities/expense.dart
features/expenses/domain/repositories/expenses_repository.dart
features/expenses/presentation/pages/expenses_page.dart
features/expenses/presentation/pages/record_expense_page.dart
features/expenses/presentation/widgets/expense_summary_cards.dart
features/expenses/presentation/widgets/expense_tile.dart


### ========NOTIFICATIONS================

features/notifications/application/notice_controller.dart
features/notifications/application/notifications_controller.dart
features/notifications/data/datasources/notifications_remote_datasource.dart
features/notifications/data/models/app_notice_model.dart
features/notifications/data/models/app_notification_model.dart
features/notifications/data/models/notification_feed_model.dart
features/notifications/data/repositories/notifications_repository_impl.dart
features/notifications/domain/entities/app_notice.dart
features/notifications/domain/entities/app_notification.dart
features/notifications/domain/entities/notification_feed.dart
features/notifications/domain/repositories/notifications_repository.dart
features/notifications/presentation/pages/notices_page.dart
features/notifications/presentation/pages/notification_center_page.dart
features/notifications/presentation/pages/notifications_page.dart
features/notifications/presentation/widgets/notice_card.dart
features/notifications/presentation/widgets/notification_tile.dart


### ========PROFILE================

features/profile/application/profile_controller.dart
features/profile/data/datasources/profile_remote_datasource.dart
features/profile/data/models/user_profile_model.dart
features/profile/data/repositories/profile_repository_impl.dart
features/profile/domain/entities/user_profile.dart
features/profile/domain/repositories/profile_repository.dart
features/profile/presentation/pages/profile_page.dart


### ========REPORTS================

features/reports/application/report_export_controller.dart
features/reports/application/reports_controller.dart
features/reports/data/datasources/reports_remote_datasource.dart
features/reports/data/models/agent_performance_model.dart
features/reports/data/models/daily_archive_model.dart
features/reports/data/models/financial_report_model.dart
features/reports/data/models/price_summary_model.dart
features/reports/data/repositories/reports_repository_impl.dart
features/reports/domain/entities/agent_performance.dart
features/reports/domain/entities/daily_archive.dart
features/reports/domain/entities/financial_report.dart
features/reports/domain/entities/price_summary.dart
features/reports/domain/entities/report_filter.dart
features/reports/domain/repositories/reports_repository.dart
features/reports/presentation/pages/filter_page.dart
features/reports/presentation/pages/prices_page.dart
features/reports/presentation/pages/reports_page.dart
features/reports/presentation/widgets/period_selector.dart
features/reports/presentation/widgets/report_filter_panel.dart
features/reports/presentation/widgets/report_summary_card.dart


### ========SEARCH================

features/search/application/search_controller.dart
features/search/data/datasources/search_remote_datasource.dart
features/search/data/models/global_search_result_model.dart
features/search/data/repositories/search_repository_impl.dart
features/search/domain/entities/global_search_result.dart
features/search/domain/repositories/search_repository.dart
features/search/presentation/pages/global_search_page.dart
features/search/presentation/widgets/search_bar.dart
features/search/presentation/widgets/search_result_tile.dart


### ========SETTINGS================

features/settings/application/settings_controller.dart
features/settings/data/datasources/security_remote_datasource.dart
features/settings/data/datasources/settings_local_datasource.dart
features/settings/data/datasources/settings_remote_datasource.dart
features/settings/data/models/app_settings_model.dart
features/settings/data/models/daily_register_model.dart
features/settings/data/models/security_token_response_model.dart
features/settings/data/models/smart_threshold_model.dart
features/settings/data/repositories/settings_repository_impl.dart
features/settings/domain/entities/app_settings.dart
features/settings/domain/entities/daily_register.dart
features/settings/domain/entities/notification_preferences.dart
features/settings/domain/entities/security_preferences.dart
features/settings/domain/entities/security_token_result.dart
features/settings/domain/entities/smart_threshold_setting.dart
features/settings/domain/repositories/settings_repository.dart
features/settings/presentation/pages/daily_closing_page.dart
features/settings/presentation/pages/language_settings_page.dart
features/settings/presentation/pages/notification_settings_page.dart
features/settings/presentation/pages/security_settings_page.dart
features/settings/presentation/pages/settings_page.dart
features/settings/presentation/pages/smart_threshold_page.dart
features/settings/presentation/pages/theme_settings_page.dart
features/settings/presentation/widgets/settings_menu_tile.dart
features/settings/presentation/widgets/settings_section.dart
features/settings/presentation/widgets/threshold_calculator.dart


### ========SYNC================

features/sync/application/connectivity_controller.dart
features/sync/application/sync_controller.dart
features/sync/data/datasources/sync_local_datasource.dart
features/sync/data/datasources/sync_remote_datasource.dart
features/sync/data/models/sync_batch_result_model.dart
features/sync/data/repositories/sync_repository_impl.dart
features/sync/domain/entities/sync_operation.dart
features/sync/domain/entities/sync_status.dart
features/sync/domain/repositories/sync_repository.dart
features/sync/presentation/pages/sync_status_page.dart
features/sync/presentation/widgets/sync_status_indicator.dart


### ========DATABASE================

core/database/tables/local_sync_state_table.dart
core/database/tables/local_cache_tables.dart
core/database/daos/users_dao.dart
core/database/daos/notifications_dao.dart
core/database/daos/settings_dao.dart
core/database/daos/commission_payouts_dao.dart
core/database/daos/audit_logs_dao.dart

### ========SECURITY================

core/security/permission_service.dart
core/security/security_token_service.dart
core/security/biometric_service.dart
core/security/session_manager.dart

### ========SERVICE================

core/services/export_service.dart
core/services/notification_service.dart
core/services/app_lifecycle_service.dart

### ========UTILS================
core/utils/decimal_utils.dart
core/utils/timezone_utils.dart
core/utils/id_generator.dart
""".split()

DIRECTORIES = ['features/commission_payouts', 'features/commission_payouts/application', 'features/commission_payouts/data', 'features/commission_payouts/domain', 'features/commission_payouts/presentation', 'features/commission_payouts/data/datasources', 'features/commission_payouts/data/models', 'features/commission_payouts/data/repositories', 'features/commission_payouts/domain/entities', 'features/commission_payouts/domain/repositories', 'features/commission_payouts/presentation/pages', 'features/commission_payouts/presentation/widgets', 'features/registers', 'features/registers/application', 'features/registers/data', 'features/registers/domain', 'features/registers/presentation', 'features/manual_review',
               'features/manual_review/application', 'features/manual_review/data', 'features/manual_review/domain', 'features/manual_review/presentation', 'features/team', 'features/team/application', 'features/team/data', 'features/team/domain', 'features/team/presentation', 'features/entitlements', 'features/entitlements/application', 'features/entitlements/data', 'features/entitlements/domain', 'features/entitlements/presentation', 'features/audit', 'features/audit/application', 'features/audit/data', 'features/audit/domain', 'features/audit/presentation', 'features/sessions', 'features/sessions/application', 'features/sessions/data', 'features/sessions/domain', 'features/sessions/presentation']


def create_project_structure():
    created = 0
    existing = 0

    LIB_DIR.mkdir(parents=True, exist_ok=True)

    # Create requested directories even when they contain no files yet.
    for relative_dir in DIRECTORIES:
        dir_path = (LIB_DIR / relative_dir).resolve()
        if not dir_path.is_relative_to(LIB_DIR.resolve()):
            raise ValueError(f"Invalid directory path: {relative_dir}")
        dir_path.mkdir(parents=True, exist_ok=True)

    for relative_path in FILES:
        file_path = (LIB_DIR / relative_path).resolve()

        # Prevent paths from escaping the lib directory.
        if not file_path.is_relative_to(LIB_DIR.resolve()):
            raise ValueError(f"Invalid file path: {relative_path}")

        file_path.parent.mkdir(parents=True, exist_ok=True)

        if not file_path.exists():
            file_path.touch()
            created += 1
        else:
            existing += 1

    print("\n====================================")
    print(" WAKALA APP STRUCTURE COMPLETED")
    print("====================================")
    print(f"Target directory : {LIB_DIR}")
    print(f"Total files      : {len(FILES)}")
    print(f"Requested dirs   : {len(DIRECTORIES)}")
    print(f"New files        : {created}")
    print(f"Existing files   : {existing}")
    print("Status           : SUCCESS")
    print("====================================\n")


if __name__ == "__main__":
    create_project_structure()
