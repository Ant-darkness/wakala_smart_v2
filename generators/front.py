#!/usr/bin/env python3
"""
WAKALA SMART Flutter lib/ scaffold generator.

Run from the wakala_smart project root:
    python front.py

Creates/updates only ./wakala_app/lib. It never edits pubspec.yaml, android/,
ios/, web/, or any file outside lib/. Existing files are preserved by default.
Use `python front.py --force` to overwrite generated scaffold files.
"""
from pathlib import Path
import argparse

LIB = Path(__file__).resolve().parent / "wakala_app" / "lib"

CORE_DIRS = [
    "core/config", "core/constants", "core/errors", "core/network",
    "core/offline", "core/router", "core/theme", "core/utils", "core/widgets",
]
CORE_FILES = [
    "main.dart",
    "core/config/app_config.dart",
    "core/constants/app_assets.dart", "core/constants/app_colors.dart",
    "core/constants/app_constants.dart", "core/constants/app_dimensions.dart",
    "core/errors/app_exceptions.dart", "core/errors/failure.dart",
    "core/network/api_client.dart", "core/network/api_endpoints.dart",
    "core/network/network_info.dart", "core/network/secure_session_store.dart",
    "core/offline/app_database.dart",
    "core/router/app_router.dart", "core/router/route_guards.dart",
    "core/router/route_names.dart",
    "core/theme/app_theme.dart", "core/theme/app_theme_mode.dart",
    "core/theme/dark_theme.dart", "core/theme/light_theme.dart",
    "core/theme/theme_controller.dart",
    "core/utils/date_time_utils.dart", "core/utils/date_utils.dart",
    "core/utils/formatters.dart", "core/utils/money_utils.dart",
    "core/utils/validators.dart",
    "core/widgets/app_button.dart", "core/widgets/app_dialog.dart",
    "core/widgets/app_empty_view.dart", "core/widgets/app_error_view.dart",
    "core/widgets/app_loading.dart", "core/widgets/app_text_field.dart",
]
FEATURES = {
    "accounts": ["accounts_controller.dart"],
    "agents": ["agents_controller.dart", "agent_creation_controller.dart"],
    "app_shell": [],
    "approvals": ["approvals_controller.dart"],
    "auth": ["auth_controller.dart", "login_controller.dart", "registration_controller.dart"],
    "capital": ["capital_controller.dart"],
    "dashboard": ["dashboard_controller.dart"],
    "debts": ["debts_controller.dart"],
    "expenses": ["expenses_controller.dart"],
    "floats": ["floats_controller.dart"],
    "ledger": ["ledger_controller.dart"],
    "lipa": ["lipa_controller.dart"],
    "networks": ["networks_controller.dart"],
    "notifications": ["notice_controller.dart", "notifications_controller.dart"],
    "onboarding": ["business_setup_controller.dart", "onboarding_controller.dart"],
    "profile": ["profile_controller.dart"],
    "registers": ["registers_controller.dart"],
    "reports": ["reports_controller.dart", "report_export_controller.dart"],
    "returns": ["returns_controller.dart"],
    "search": ["search_controller.dart"],
    "settings": ["settings_controller.dart"],
    "sync": ["connectivity_controller.dart", "sync_controller.dart"],
    "team": ["team_controller.dart"],
    "transactions": ["transactions_controller.dart", "transaction_details_controller.dart"],
}
STANDARD_SUBDIRS = [
    "application", "data/datasources", "data/models", "data/repositories",
    "domain/entities", "domain/repositories", "presentation/pages",
    "presentation/widgets",
]
FEATURE_FILES = {
    "app_shell": {
        "presentation/pages": ["app_shell_page.dart"],
        "presentation/widgets": ["account_switcher.dart", "app_drawer.dart",
                                 "app_top_bar.dart", "drawer_menu_item.dart"],
    },
    "auth": {
        "data/datasources": ["auth_local_datasource.dart", "auth_remote_datasource.dart"],
        "data/models": ["auth_user_model.dart", "login_request_model.dart", "register_request_model.dart"],
        "data/repositories": ["auth_repository_impl.dart"],
        "domain/entities": ["auth_tokens.dart", "auth_user.dart", "user_role.dart"],
        "domain/repositories": ["auth_repository.dart"],
        "presentation/pages": ["account_type_selection_page.dart", "forgot_password_page.dart",
                               "login_page.dart", "otp_verification_page.dart", "registration_page.dart"],
        "presentation/widgets": ["account_type_card.dart", "login_form.dart",
                                 "password_field.dart", "registration_form.dart"],
    },
    "dashboard": {
        "presentation/pages": ["dashboard_page.dart", "network_drilldown_page.dart"],
        "presentation/widgets": ["capital_summary_card.dart", "debt_summary_card.dart",
                                 "network_summary_card.dart", "profit_summary_card.dart",
                                 "recent_activity_list.dart", "transaction_count_card.dart"],
    },
    "transactions": {
        "data/datasources": ["transactions_local_datasource.dart", "transactions_remote_datasource.dart",
                             "transaction_outbox_local_datasource.dart"],
        "data/models": ["transaction_model.dart", "transaction_query_model.dart",
                        "transaction_return_model.dart"],
        "data/repositories": ["transactions_repository_impl.dart"],
        "domain/entities": ["offline_transaction_draft.dart", "transaction.dart",
                            "transaction_direction.dart", "transaction_status.dart"],
        "domain/repositories": ["transactions_repository.dart"],
        "presentation/pages": ["record_transaction_page.dart", "returned_transactions_page.dart",
                               "transactions_page.dart", "transaction_details_page.dart"],
        "presentation/widgets": ["transaction_direction_badge.dart", "transaction_filter_sheet.dart",
                                 "transaction_list_tile.dart", "transaction_status_badge.dart"],
    },
    "sync": {
        "data/datasources": ["sync_local_datasource.dart", "sync_remote_datasource.dart"],
        "data/repositories": ["sync_repository_impl.dart"],
        "domain/entities": ["sync_operation.dart", "sync_status.dart"],
        "domain/repositories": ["sync_repository.dart"],
        "presentation/widgets": ["sync_status_indicator.dart"],
    },
    "networks": {
        "presentation/pages": ["networks_page.dart", "network_details_page.dart"],
        "presentation/widgets": ["network_card.dart", "network_float_card.dart"],
    },
    "capital": {
        "presentation/pages": ["capital_page.dart", "capital_injection_page.dart",
                               "edit_master_capital_page.dart", "edit_floats_page.dart",
                               "float_shift_page.dart", "cash_on_hand_threshold_page.dart"],
    },
    "debts": {
        "presentation/pages": ["debts_page.dart", "debt_details_page.dart",
                               "record_debt_page.dart", "repayment_page.dart"],
    },
    "expenses": {
        "presentation/pages": ["expenses_page.dart", "record_expense_page.dart",
                               "cash_debt_tracker_page.dart"],
    },
    "lipa": {
        "presentation/pages": ["lipa_dashboard_page.dart", "lipa_numbers_page.dart",
                               "lipa_transactions_page.dart", "lipa_fee_rules_page.dart"],
    },
    "approvals": {"presentation/pages": ["approvals_inbox_page.dart", "my_requests_page.dart"]},
    "registers": {"presentation/pages": ["daily_register_page.dart", "daily_closing_page.dart"]},
    "reports": {"presentation/pages": ["reports_page.dart", "filter_page.dart", "prices_page.dart"]},
    "notifications": {"presentation/pages": ["notifications_page.dart", "notices_page.dart"]},
    "profile": {"presentation/pages": ["profile_page.dart", "edit_profile_page.dart"]},
    "settings": {"presentation/pages": ["settings_page.dart", "security_settings_page.dart",
                                        "theme_settings_page.dart", "language_settings_page.dart"]},
    "agents": {"presentation/pages": ["agents_list_page.dart", "agent_details_page.dart",
                                      "agent_performance_page.dart", "create_agent_page.dart"]},
    "onboarding": {"presentation/pages": ["business_owner_setup_page.dart",
                                          "normal_agent_setup_page.dart",
                                          "security_token_setup_page.dart"]},
    "search": {"presentation/pages": ["global_search_page.dart"]},
    "team": {"presentation/pages": ["team_page.dart", "invite_member_page.dart"]},
    "returns": {"presentation/pages": ["returned_transactions_page.dart"]},
    "floats": {"presentation/pages": ["float_alerts_page.dart", "float_shift_page.dart"]},
    "ledger": {"presentation/pages": ["ledger_accounts_page.dart", "ledger_entries_page.dart"]},
}
MODULE_ORDER = [
    ("wakala_smart-module01", "auth", "Authentication and account access"),
    ("wakala_smart-module02", "onboarding", "Business and agent onboarding"),
    ("wakala_smart-module03", "app_shell", "Application shell and navigation"),
    ("wakala_smart-module04", "dashboard", "Dashboard and network summaries"),
    ("wakala_smart-module05", "networks", "Mobile money networks and float"),
    ("wakala_smart-module06", "transactions",
     "Transactions and transaction details"),
    ("wakala_smart-module07", "lipa", "LIPA services, fees and profit"),
    ("wakala_smart-module08", "ledger", "Accounting ledger and chart of accounts"),
    ("wakala_smart-module09", "capital", "Master capital and float management"),
    ("wakala_smart-module10", "expenses", "Expenses and personal cash tracking"),
    ("wakala_smart-module11", "debts", "Debtors and repayments"),
    ("wakala_smart-module12", "approvals", "Approval requests and inbox"),
    ("wakala_smart-module13", "registers", "Daily registers and closing"),
    ("wakala_smart-module14", "reports", "Reports, filters and exports"),
    ("wakala_smart-module15", "notifications", "Notifications and notices"),
    ("wakala_smart-module16", "agents", "Agent management"),
    ("wakala_smart-module17", "team", "Team and member management"),
    ("wakala_smart-module18", "profile", "User profile"),
    ("wakala_smart-module19", "settings", "Application and security settings"),
    ("wakala_smart-module20", "returns", "Returned and reversed transactions"),
    ("wakala_smart-module21", "floats", "Float alerts and threshold monitoring"),
    ("wakala_smart-module22", "sync", "Offline-first storage and synchronization"),
    ("wakala_smart-module23", "accounts", "Financial accounts"),
    ("wakala_smart-module24", "search", "Global search"),
]


def dart_stub(path: str) -> str:
    name = Path(path).stem
    class_name = "".join(part.capitalize() for part in name.split("_"))
    return f'/// WAKALA SMART scaffold: {path}\\n/// Implement this component and add tests before production use.\\n\\n'


def write_file(relative_path: str, content: str, force: bool) -> None:
    path = LIB / relative_path
    path.parent.mkdir(parents=True, exist_ok=True)
    if path.exists() and not force:
        return
    path.write_text(content, encoding="utf-8")


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Generate WAKALA SMART Flutter lib structure.")
    parser.add_argument("--force", action="store_true",
                        help="Overwrite generated files.")
    args = parser.parse_args()
    LIB.mkdir(parents=True, exist_ok=True)
    for directory in CORE_DIRS:
        (LIB / directory).mkdir(parents=True, exist_ok=True)
    for rel in CORE_FILES:
        if rel == "main.dart":
            content = """import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WakalaSmartApp());
}

class WakalaSmartApp extends StatelessWidget {
  const WakalaSmartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WAKALA SMART',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF075B3A)),
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(child: Text('WAKALA SMART')),
      ),
    );
  }
}
"""
        elif rel.endswith("app_colors.dart"):
            content = """import 'package:flutter/material.dart';

abstract final class AppColors {
  static const deepGreen = Color(0xFF075B3A);
  static const white = Color(0xFFFFFFFF);
  static const red = Color(0xFFC62828);
  static const blue = Color(0xFF1565C0);
  static const orange = Color(0xFFEF6C00);
  static const amber = Color(0xFFF9A825);
  static const slate = Color(0xFF1E293B);
}
"""
        else:
            content = dart_stub(rel)
        write_file(rel, content, args.force)
    for feature, controllers in FEATURES.items():
        for subdir in STANDARD_SUBDIRS:
            (LIB / "features" / feature / subdir).mkdir(parents=True, exist_ok=True)
        for controller in controllers:
            write_file(f"features/{feature}/application/{controller}",
                       dart_stub(f"features/{feature}/application/{controller}"), args.force)
        for subdir, filenames in FEATURE_FILES.get(feature, {}).items():
            for filename in filenames:
                rel = f"features/{feature}/{subdir}/{filename}"
                write_file(rel, dart_stub(rel), args.force)
        write_file(f"features/{feature}/README.md",
                   f"# {feature.replace('_', ' ').title()}\\n\\nFeature-first module. Keep presentation, domain, data and application responsibilities separated.\\n",
                   args.force)
    write_file("l10n/language_controller.dart",
               dart_stub("l10n/language_controller.dart"), args.force)
    write_file("l10n/app_localizations.dart",
               dart_stub("l10n/app_localizations.dart"), args.force)
    module_doc = ["# WAKALA SMART Flutter module register", "",
                  "Stable module identifiers for planning and chat references. "
                  "Dart feature folders retain valid snake_case names.", "",
                  "| Module ID | Feature folder | Responsibility |", "|---|---|---|"]
    for module_id, folder, description in MODULE_ORDER:
        module_doc.append(
            f"| `{module_id}` | `features/{folder}/` | {description} |")
    write_file("MODULES.md", "\\n".join(module_doc) + "\\n", args.force)
    print(f"Flutter lib scaffold created at: {LIB}")
    print("Only wakala_app/lib was modified.")
    print("Existing files were preserved." if not args.force else "Generated files were overwritten where applicable.")


if __name__ == "__main__":
    main()
