import 'package:get/get.dart';
import 'package:vmovexa/app/modules/roles/driver/edit_profile/bindings/driver_edit_profile_binding.dart';
import 'package:vmovexa/app/modules/roles/driver/edit_profile/view/driver_edit_profile_view.dart';
import 'package:vmovexa/app/modules/roles/driver/profile/bindings/driver_bindings.dart';
import 'package:vmovexa/app/modules/roles/driver/profile/driver_documents/bindings/driver_documents_binding.dart';
import 'package:vmovexa/app/modules/roles/driver/profile/driver_documents/view/driver_documents_view.dart';
import 'package:vmovexa/app/modules/roles/driver/profile/view/driver_profile_view.dart';
import 'package:vmovexa/app/modules/roles/driver/report/bindings/report_incident_binding.dart';
import 'package:vmovexa/app/modules/roles/driver/report/view/incident_details_view.dart';
import 'package:vmovexa/app/modules/roles/driver/schedule/bindings/schedule_binding.dart';
import 'package:vmovexa/app/modules/roles/driver/schedule/view/schedule_view.dart';
import 'package:vmovexa/app/modules/roles/driver/report/bindings/driver_incidents_list_binding.dart';
import 'package:vmovexa/app/modules/roles/driver/report/view/driver_incidents_list_view.dart';
import 'package:vmovexa/app/modules/roles/driver/report/view/driver_incident_detail_view.dart';
import 'package:vmovexa/app/modules/roles/finance/revenue_reporting/bindings/revenue_reporting_binding.dart';
import 'package:vmovexa/app/modules/roles/finance/revenue_reporting/view/revenue_reporting_view.dart';
import 'package:vmovexa/app/modules/roles/finance/revenue_reporting/bindings/report_details_binding.dart';
import 'package:vmovexa/app/modules/roles/finance/revenue_reporting/view/report_details_view.dart';
import 'package:vmovexa/app/modules/roles/finance/subscriptions/bindings/subscriptions_binding.dart';
import 'package:vmovexa/app/modules/roles/finance/subscriptions/view/subscriptions_view.dart';
import 'package:vmovexa/app/modules/roles/finance/subscriptions/onboard_tenant/bindings/onboard_tenant_binding.dart';
import 'package:vmovexa/app/modules/roles/finance/subscriptions/onboard_tenant/view/onboard_tenant_view.dart';
import 'package:vmovexa/app/modules/roles/technician/technician_dashboard/bindings/technician_dashboard_bindings.dart';
import '../modules/roles/driver/driver_dashboard/bindings/driver_dashboard_bindings.dart';
import '../modules/roles/driver/driver_dashboard/view/driver_dashboard_view.dart';
import '../modules/roles/driver/notification/bindings/notifications_driver_binding.dart';
import '../modules/roles/driver/notification/view/notifications_driver_view.dart';
import '../modules/roles/driver/profile/help_support/bindings/help_support_binding.dart';
import '../modules/roles/driver/profile/help_support/view/driver_help_support_view.dart';
import '../modules/roles/driver/profile/help_support/bindings/driver_support_history_binding.dart';
import '../modules/roles/driver/profile/help_support/view/driver_support_history_view.dart';
import '../modules/roles/driver/profile/help_support/bindings/driver_ticket_conversation_binding.dart';
import '../modules/roles/driver/profile/help_support/view/driver_ticket_conversation_view.dart';
import '../modules/roles/driver/routes/bindings/my_route_binding.dart';
import '../modules/roles/driver/routes/view/my_route_view.dart';
import '../modules/roles/driver/work_orders/bindings/driver_work_orders_binding.dart';
import '../modules/roles/driver/work_orders/views/driver_work_orders_view.dart';
import '../modules/roles/driver/work_orders/views/driver_create_work_order_view.dart';
import '../modules/roles/driver/work_orders/views/driver_work_order_details_view.dart';
import '../modules/roles/driver/trips/binding/driver_completed_trips_binding.dart';
import '../modules/roles/driver/trips/view/driver_completed_trips_view.dart';
import '../modules/roles/finance/finance_dashboard/bindings/finance_dashboard_bindings.dart';
import '../modules/roles/finance/finance_dashboard/view/finance_dashboard_view.dart';
import '../modules/roles/finance/finance_profile/help-support/bindings/finance_help_support_binding.dart';
import '../modules/roles/finance/finance_profile/help-support/view/finance_help_support_view.dart';
import '../modules/roles/finance/finance_profile/help-support/bindings/finance_raise_ticket_binding.dart';
import '../modules/roles/finance/finance_profile/help-support/view/finance_raise_ticket_view.dart';
import '../modules/roles/finance/finance_profile/notification_preference/bindings/notification_preferences_binding.dart';
import '../modules/roles/finance/finance_profile/notification_preference/view/notification_preferences_view.dart';
import '../modules/roles/finance/finance_profile/profile/bindings/finance_profile_binding.dart';
import '../modules/roles/finance/finance_profile/profile/view/finance_profile_view.dart';
import '../modules/roles/finance/finance_profile/edit_profile/bindings/finance_edit_profile_binding.dart';
import '../modules/roles/finance/finance_profile/edit_profile/view/finance_edit_profile_view.dart';
import '../modules/roles/finance/finance_profile/setting/bindings/finance_settings_binding.dart';
import '../modules/roles/finance/finance_profile/setting/view/finance_settings_view.dart' show FinanceSettingsView;
import '../modules/roles/finance/campaign_payments/bindings/campaign_payments_binding.dart';
import '../modules/roles/finance/campaign_payments/campaign_payment_details/binding/campaign_payment_details_binding.dart';
import '../modules/roles/finance/campaign_payments/campaign_payment_details/view/campaign_payment_details_view.dart';
import '../modules/roles/finance/campaign_payments/view/campaign_payments_view.dart';
import '../modules/roles/finance/invoice/bindings/invoice_binding.dart';
import '../modules/roles/finance/invoice/generate_invoice/bindings/generate_invoice_binding.dart';
import '../modules/roles/finance/invoice/generate_invoice/view/generate_invoice_view.dart';
import '../modules/roles/finance/invoice/invoice_details/binding/invoice_details_binding.dart';
import '../modules/roles/finance/invoice/invoice_details/view/invoice_details_view.dart';
import '../modules/roles/finance/invoice/view/invoice_view.dart';
import '../modules/roles/finance/payment_detail/bindings/payment_detail_binding.dart';
import '../modules/roles/finance/payment_detail/view/payment_detail_view.dart';
import '../modules/roles/finance/gst_management/bindings/gst_management_binding.dart';
import '../modules/roles/finance/gst_management/view/gst_management_view.dart';
import '../modules/roles/finance/financial reconciliation/bindings/financial_reconciliation_binding.dart';
import '../modules/roles/finance/financial reconciliation/view/financial_reconciliation_view.dart';
import '../modules/roles/finance/notifications/bindings/finance_notifications_binding.dart';
import '../modules/roles/finance/notifications/view/finance_notifications_view.dart';
import '../modules/roles/finance/payments/view/finance_payments_view.dart';
import '../modules/roles/finance/reports/view/finance_reports_view.dart';
import '../modules/roles/technician/alert_notification/bindings/alerts_binding.dart';
import '../modules/roles/technician/alert_notification/view/alerts_view.dart';
import '../modules/roles/technician/connectivity_troubleshooting/bindings/connectivity_troubleshooting_binding.dart';
import '../modules/roles/technician/connectivity_troubleshooting/view/connectivity_troubleshooting_view.dart';
import '../modules/roles/technician/device_diagostics/bindings/device_diagnostics_binding.dart';
import '../modules/roles/technician/device_diagostics/view/device_diagnostics_view.dart';
import '../modules/roles/technician/display_devices/register_new_device/bindings/register_device_binding.dart';
import '../modules/roles/technician/display_devices/register_new_device/view/register_device_view.dart';
import '../modules/roles/technician/display_devices/device_details/bindings/edge_device_detail_binding.dart';
import '../modules/roles/technician/display_devices/device_details/view/edge_device_detail_view.dart';
import '../modules/roles/technician/gps_installation/bindings/gps_installation_binding.dart';
import '../modules/roles/technician/gps_installation/view/gps_installation_view.dart';
import '../modules/roles/technician/hardware_configuration/bindings/hardware_config_binding.dart';
import '../modules/roles/technician/hardware_configuration/views/hardware_configuration_view.dart';
import '../modules/roles/technician/hardware_status/bindings/hardware_status_binding.dart';
import '../modules/roles/technician/hardware_status/view/hardware_status_view.dart';
import '../modules/roles/technician/profile/bindings/profile_binding.dart';
import '../modules/roles/technician/profile/view/profile_view.dart';
import '../modules/roles/technician/edit_profile/bindings/edit_profile_binding.dart';
import '../modules/roles/technician/edit_profile/view/edit_profile_view.dart';
import '../modules/roles/technician/profile/help_support/bindings/tech_help_support_binding.dart';
import '../modules/roles/technician/profile/help_support/view/tech_help_support_view.dart';
import '../modules/roles/technician/profile/help_support/bindings/tech_support_history_binding.dart';
import '../modules/roles/technician/profile/help_support/view/tech_support_history_view.dart';
import '../modules/roles/technician/profile/help_support/bindings/tech_ticket_conversation_binding.dart';
import '../modules/roles/technician/profile/help_support/view/tech_ticket_conversation_view.dart';
import '../modules/roles/technician/technician_dashboard/view/technician_dashboard_view.dart';
import '../modules/roles/technician/work_orders/bindings/tech_work_orders_binding.dart';
import '../modules/roles/technician/work_orders/views/tech_work_orders_view.dart';
import '../modules/roles/technician/work_orders/bindings/tech_work_order_detail_binding.dart';
import '../modules/roles/technician/work_orders/views/tech_work_order_detail_view.dart';
import '../modules/roles/technician/edge_setup/bindings/tech_edge_setup_binding.dart';
import '../modules/roles/technician/edge_setup/views/tech_edge_setup_view.dart';
import 'app_routes.dart';

import '../modules/splash/bindings/splash_binding.dart';
import '../modules/splash/views/splash_view.dart';

import '../modules/onboarding/bindings/onboarding_binding.dart';
import '../modules/onboarding/views/onboarding_view.dart';

import '../modules/auth/register/bindings/register_binding.dart';
import '../modules/auth/register/views/register_view.dart';

import '../modules/auth/login/bindings/login_binding.dart';
import '../modules/auth/login/views/login_view.dart';

import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';

import '../modules/auth/otp_verify/bindings/otp_verify_binding.dart';
import '../modules/auth/otp_verify/views/otp_verify_view.dart';

import '../modules/auth/forgot_password/bindings/forgot_password_binding.dart';
import '../modules/auth/forgot_password/views/forgot_password_view.dart';

import '../modules/auth/reset_password/bindings/reset_password_binding.dart';
import '../modules/auth/reset_password/views/reset_password_view.dart';

import '../modules/auth/password_updated/bindings/password_updated_binding.dart';
import '../modules/auth/password_updated/views/password_updated_view.dart';

import '../modules/roles/fleet_operator/dashboard/bindings/dashboard_binding.dart';
import '../modules/roles/fleet_operator/dashboard/views/dashboard_view.dart';

import '../modules/roles/fleet_operator/fleet_list/bindings/fleet_list_binding.dart';
import '../modules/roles/fleet_operator/fleet_list/views/fleet_list_view.dart';

import '../modules/roles/fleet_operator/add_fleet/bindings/add_fleet_binding.dart';
import '../modules/roles/fleet_operator/add_fleet/views/add_fleet_view.dart';

import '../modules/roles/fleet_operator/fleet_details/bindings/fleet_details_binding.dart';
import '../modules/roles/fleet_operator/fleet_details/views/fleet_details_view.dart';

import '../modules/roles/fleet_operator/add_vehicle/bindings/add_vehicle_binding.dart';
import '../modules/roles/fleet_operator/add_vehicle/views/add_vehicle_view.dart';

import '../modules/roles/placeholder/views/role_placeholder_view.dart';

import '../modules/roles/fleet_operator/add_driver/bindings/add_driver_binding.dart';
import '../modules/roles/fleet_operator/add_driver/views/add_driver_view.dart';
import '../modules/roles/fleet_operator/driver_details/bindings/driver_details_binding.dart';
import '../modules/roles/fleet_operator/driver_details/views/driver_details_view.dart';
import '../modules/roles/fleet_operator/depots_list/bindings/depots_list_binding.dart';
import '../modules/roles/fleet_operator/depots_list/views/depots_list_view.dart';
import '../modules/roles/fleet_operator/depot_details/bindings/depot_details_binding.dart';
import '../modules/roles/fleet_operator/depot_details/views/depot_details_view.dart';
import '../modules/roles/fleet_operator/add_depot/bindings/add_depot_binding.dart';
import '../modules/roles/fleet_operator/add_depot/views/add_depot_view.dart';
import '../modules/roles/fleet_operator/routes_list/bindings/routes_list_binding.dart';
import '../modules/roles/fleet_operator/routes_list/views/routes_list_view.dart';
import '../modules/roles/fleet_operator/route_details/bindings/route_details_binding.dart';
import '../modules/roles/fleet_operator/route_details/views/route_details_view.dart';
import '../modules/roles/fleet_operator/add_route/bindings/add_route_binding.dart';
import '../modules/roles/fleet_operator/add_route/views/add_route_view.dart';

import '../modules/roles/fleet_operator/gps_list/bindings/gps_list_binding.dart';
import '../modules/roles/fleet_operator/gps_list/views/gps_list_view.dart';
import '../modules/roles/fleet_operator/gps_details/bindings/gps_details_binding.dart';
import '../modules/roles/fleet_operator/gps_details/views/gps_details_view.dart';
import '../modules/roles/fleet_operator/add_gps/bindings/add_gps_binding.dart';
import '../modules/roles/fleet_operator/add_gps/views/add_gps_view.dart';

import '../modules/roles/fleet_operator/assign_driver/bindings/assign_driver_binding.dart';
import '../modules/roles/fleet_operator/assign_driver/views/assign_driver_view.dart';

import '../modules/roles/fleet_operator/assign_gps/bindings/assign_gps_binding.dart';
import '../modules/roles/fleet_operator/assign_gps/views/assign_gps_view.dart';

import '../modules/roles/fleet_operator/setup_complete/bindings/setup_complete_binding.dart';
import '../modules/roles/fleet_operator/setup_complete/views/setup_complete_view.dart';

import '../modules/roles/fleet_operator/live_tracking/bindings/live_tracking_binding.dart';
import '../modules/roles/fleet_operator/live_tracking/views/live_tracking_view.dart';

import '../modules/roles/fleet_operator/trips_list/bindings/trips_list_binding.dart';
import '../modules/roles/fleet_operator/trips_list/views/trips_list_view.dart';
import '../modules/roles/fleet_operator/vehicle_slots/bindings/vehicle_slots_binding.dart';
import '../modules/roles/fleet_operator/vehicle_slots/views/vehicle_slots_view.dart';
import '../modules/roles/fleet_operator/vehicle_slot_details/bindings/vehicle_slot_details_binding.dart';
import '../modules/roles/fleet_operator/vehicle_slot_details/views/vehicle_slot_details_view.dart';
import '../modules/roles/fleet_operator/schedule_slot/bindings/schedule_slot_binding.dart';
import '../modules/roles/fleet_operator/schedule_slot/views/schedule_slot_view.dart';

import '../modules/roles/fleet_operator/trip_details/bindings/trip_details_binding.dart';
import '../modules/roles/fleet_operator/trip_details/views/trip_details_view.dart';

import '../modules/roles/fleet_operator/technician_requests/bindings/technician_requests_binding.dart';
import '../modules/roles/fleet_operator/technician_requests/views/technician_requests_view.dart';
import '../modules/roles/fleet_operator/create_technician_request/bindings/create_technician_request_binding.dart';
import '../modules/roles/fleet_operator/create_technician_request/views/create_technician_request_view.dart';
import '../modules/roles/fleet_operator/technician_request_details/bindings/technician_request_details_binding.dart';
import '../modules/roles/fleet_operator/technician_request_details/views/technician_request_details_view.dart';

import '../modules/roles/fleet_operator/vehicle_details/bindings/vehicle_details_binding.dart';
import '../modules/roles/fleet_operator/vehicle_details/views/vehicle_details_view.dart';

import '../modules/roles/fleet_operator/emergency_incidents/bindings/emergency_incidents_binding.dart';
import '../modules/roles/fleet_operator/emergency_incidents/views/emergency_incidents_list_view.dart';
import '../modules/roles/fleet_operator/emergency_incidents/views/emergency_incident_details_view.dart';
import '../modules/roles/fleet_operator/emergency_incidents/views/report_incident_view.dart';

import '../modules/roles/fleet_operator/notifications/bindings/notifications_binding.dart';
import '../modules/roles/fleet_operator/notifications/views/notifications_view.dart';

import '../modules/roles/fleet_operator/trip_report/bindings/trip_report_binding.dart';
import '../modules/roles/fleet_operator/trip_report/views/trip_report_view.dart';

import '../modules/roles/fleet_operator/vehicle_analytics/bindings/vehicle_analytics_binding.dart';
import '../modules/roles/fleet_operator/vehicle_analytics/views/vehicle_analytics_view.dart';

import '../modules/roles/fleet_operator/activity_logs/bindings/activity_logs_binding.dart';
import '../modules/roles/fleet_operator/activity_logs/views/activity_logs_view.dart';

import '../modules/roles/fleet_operator/account_settings/bindings/account_settings_binding.dart';
import '../modules/roles/fleet_operator/account_settings/views/account_settings_view.dart';

import '../modules/roles/fleet_operator/change_password/bindings/change_password_binding.dart';
import '../modules/roles/fleet_operator/change_password/views/change_password_view.dart';

import '../modules/roles/fleet_operator/notification_settings/bindings/notification_settings_binding.dart';
import '../modules/roles/fleet_operator/notification_settings/views/notification_settings_view.dart';

import '../modules/roles/fleet_operator/help_support/bindings/help_support_binding.dart';
import '../modules/roles/fleet_operator/help_support/views/help_support_view.dart';

import '../modules/roles/fleet_operator/support_history/bindings/support_history_binding.dart';
import '../modules/roles/fleet_operator/support_history/views/support_history_view.dart';

import '../modules/roles/fleet_operator/privacy_policy/bindings/privacy_policy_binding.dart';
import '../modules/roles/fleet_operator/privacy_policy/views/privacy_policy_view.dart';

import '../modules/roles/fleet_operator/terms_conditions/bindings/terms_conditions_binding.dart';
import '../modules/roles/fleet_operator/terms_conditions/views/terms_conditions_view.dart';

import '../modules/roles/advertiser/dashboard/bindings/advertiser_dashboard_binding.dart';
import '../modules/roles/advertiser/dashboard/views/advertiser_dashboard_view.dart';

import '../modules/roles/advertiser/create_campaign/bindings/create_campaign_binding.dart';
import '../modules/roles/advertiser/create_campaign/views/create_campaign_view.dart';

import '../modules/roles/advertiser/campaign_details/bindings/campaign_details_binding.dart';
import '../modules/roles/advertiser/campaign_details/views/campaign_details_view.dart';
import '../modules/roles/advertiser/record_offline_payment/bindings/record_offline_payment_binding.dart';
import '../modules/roles/advertiser/record_offline_payment/views/record_offline_payment_view.dart';

import '../modules/roles/advertiser/campaign_analytics/bindings/campaign_analytics_binding.dart';
import '../modules/roles/advertiser/campaign_analytics/views/campaign_analytics_view.dart';
import '../modules/roles/advertiser/leads/bindings/advertiser_leads_binding.dart';
import '../modules/roles/advertiser/leads/views/advertiser_leads_view.dart';
import '../modules/roles/advertiser/leads/bindings/advertiser_lead_details_binding.dart';
import '../modules/roles/advertiser/leads/views/advertiser_lead_details_view.dart';

import '../modules/roles/advertiser/reports/bindings/advertiser_reports_binding.dart';
import '../modules/roles/advertiser/reports/views/advertiser_reports_view.dart';

import '../modules/roles/advertiser/billing/bindings/advertiser_billing_binding.dart';
import '../modules/roles/advertiser/billing/views/advertiser_billing_view.dart';

import '../modules/roles/advertiser/profile/bindings/advertiser_profile_binding.dart';
import '../modules/roles/advertiser/profile/views/advertiser_profile_view.dart';
import '../modules/roles/advertiser/profile/views/advertiser_edit_profile_view.dart';
import '../modules/roles/advertiser/change_password/bindings/advertiser_change_password_binding.dart';
import '../modules/roles/advertiser/change_password/views/advertiser_change_password_view.dart';
import '../modules/roles/advertiser/notification_settings/bindings/advertiser_notification_settings_binding.dart';
import '../modules/roles/advertiser/notification_settings/views/advertiser_notification_settings_view.dart';
import '../modules/roles/advertiser/help_support/bindings/advertiser_help_support_binding.dart';
import '../modules/roles/advertiser/help_support/views/advertiser_help_support_view.dart';
import '../modules/roles/advertiser/help_support/views/advertiser_raise_ticket_view.dart';
import '../modules/roles/advertiser/help_support/views/advertiser_support_history_view.dart';
import '../modules/roles/advertiser/notifications/bindings/advertiser_notifications_binding.dart';
import '../modules/roles/advertiser/notifications/views/advertiser_notifications_view.dart';

import '../modules/roles/government/dashboard/bindings/government_dashboard_binding.dart';
import '../modules/roles/government/dashboard/views/government_dashboard_view.dart';
import '../modules/roles/government/create_campaign/bindings/gov_create_campaign_binding.dart';
import '../modules/roles/government/create_campaign/views/gov_create_campaign_view.dart';
import '../modules/roles/government/campaign_details/bindings/gov_campaign_details_binding.dart';
import '../modules/roles/government/campaign_details/views/gov_campaign_details_view.dart';
import '../modules/roles/government/emergency_details/bindings/gov_emergency_details_binding.dart';
import '../modules/roles/government/emergency_details/views/gov_emergency_details_view.dart';
import '../modules/roles/government/emergency_details/bindings/gov_edit_emergency_binding.dart';
import '../modules/roles/government/emergency_details/views/gov_edit_emergency_view.dart';
import '../modules/roles/government/billing_invoices/bindings/gov_billing_invoices_binding.dart';
import '../modules/roles/government/billing_invoices/views/gov_billing_invoices_view.dart';
import '../modules/roles/government/compliance_reports/bindings/gov_compliance_reports_binding.dart';
import '../modules/roles/government/compliance_reports/views/gov_compliance_reports_view.dart';
import '../modules/roles/government/live_tracking/bindings/gov_live_tracking_binding.dart';
import '../modules/roles/government/live_tracking/views/gov_live_tracking_view.dart';
import '../modules/roles/government/leads/bindings/gov_leads_binding.dart';
import '../modules/roles/government/leads/views/gov_leads_view.dart';
import '../modules/roles/government/leads/bindings/gov_lead_details_binding.dart';
import '../modules/roles/government/leads/views/gov_lead_details_view.dart';
import '../modules/roles/government/help_support/bindings/gov_help_support_binding.dart';
import '../modules/roles/government/help_support/views/gov_help_support_view.dart';
import '../modules/roles/government/help_support/views/gov_raise_ticket_view.dart';
import '../modules/roles/government/help_support/views/gov_support_history_view.dart';

class AppPages {
   static const INITIAL = Routes.SPLASH;
  //static const INITIAL = Routes.FINANCE_DASHBOARD;

  static final routes = [
    GetPage(
      name: Routes.SPLASH,
      page: () => const SplashView(),
      binding: SplashBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.ONBOARDING,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.REGISTER,
      page: () => const RegisterView(),
      binding: RegisterBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.LOGIN,
      page: () => const LoginView(),
      binding: LoginBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.OTP_VERIFY,
      page: () => const OtpVerifyView(),
      binding: OtpVerifyBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FORGOT_PASSWORD,
      page: () => const ForgotPasswordView(),
      binding: ForgotPasswordBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.RESET_PASSWORD,
      page: () => const ResetPasswordView(),
      binding: ResetPasswordBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.PASSWORD_UPDATED,
      page: () => const PasswordUpdatedView(),
      binding: PasswordUpdatedBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.FLEET_OP_DASHBOARD,
      page: () => const FleetOpDashboardView(),
      binding: FleetOpDashboardBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.FLEET_LIST,
      page: () => const FleetListView(),
      binding: FleetListBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ADD_FLEET,
      page: () => const AddFleetView(),
      binding: AddFleetBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FLEET_DETAILS,
      page: () => const FleetDetailsView(),
      binding: FleetDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ADD_VEHICLE,
      page: () => const AddVehicleView(),
      binding: AddVehicleBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ROLE_PLACEHOLDER,
      page: () => const RolePlaceholderView(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.ADD_DRIVER,
      page: () => const AddDriverView(),
      binding: AddDriverBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.DRIVER_DETAILS,
      page: () => const DriverDetailsView(),
      binding: DriverDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.DEPOTS_LIST,
      page: () => const DepotsListView(),
      binding: DepotsListBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.DEPOT_DETAILS,
      page: () => const DepotDetailsView(),
      binding: DepotDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ADD_DEPOT,
      page: () => const AddDepotView(),
      binding: AddDepotBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ROUTES_LIST,
      page: () => const RoutesListView(),
      binding: RoutesListBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ROUTE_DETAILS,
      page: () => const RouteDetailsView(),
      binding: RouteDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ADD_ROUTE,
      page: () => const AddRouteView(),
      binding: AddRouteBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.GPS_LIST,
      page: () => const GpsListView(),
      binding: GpsListBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.GPS_DETAILS,
      page: () => const GpsDetailsView(),
      binding: GpsDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ADD_GPS,
      page: () => const AddGpsView(),
      binding: AddGpsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ASSIGN_DRIVER,
      page: () => const AssignDriverView(),
      binding: AssignDriverBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ASSIGN_GPS,
      page: () => const AssignGpsView(),
      binding: AssignGpsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.SETUP_COMPLETE,
      page: () => const SetupCompleteView(),
      binding: SetupCompleteBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.LIVE_TRACKING,
      page: () => const LiveTrackingView(),
      binding: LiveTrackingBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FLEET_TRIPS,
      page: () => const TripsListView(),
      binding: TripsListBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FLEET_VEHICLE_SLOTS,
      page: () => const VehicleSlotsView(),
      binding: VehicleSlotsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FLEET_VEHICLE_SLOT_DETAILS,
      page: () => const VehicleSlotDetailsView(),
      binding: VehicleSlotDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FLEET_SCHEDULE_SLOT,
      page: () => const ScheduleSlotView(),
      binding: ScheduleSlotBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.TRIP_DETAILS,
      page: () => const TripDetailsView(),
      binding: TripDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.TECHNICIAN_REQUESTS,
      page: () => const TechnicianRequestsView(),
      binding: TechnicianRequestsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.CREATE_TECHNICIAN_REQUEST,
      page: () => const CreateTechnicianRequestView(),
      binding: CreateTechnicianRequestBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.TECHNICIAN_REQUEST_DETAILS,
      page: () => const TechnicianRequestDetailsView(),
      binding: TechnicianRequestDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.VEHICLE_DETAILS,
      page: () => const VehicleDetailsView(),
      binding: VehicleDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FLEET_INCIDENTS,
      page: () => const EmergencyIncidentsListView(),
      binding: EmergencyIncidentsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FLEET_INCIDENT_DETAILS,
      page: () => const EmergencyIncidentDetailsView(),
      binding: EmergencyIncidentsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FLEET_REPORT_INCIDENT,
      page: () => const ReportIncidentView(),
      binding: EmergencyIncidentsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.NOTIFICATIONS_LIST,
      page: () => const NotificationsView(),
      binding: NotificationsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.TRIP_REPORT,
      page: () => const TripReportView(),
      binding: TripReportBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.VEHICLE_ANALYTICS,
      page: () => const VehicleAnalyticsView(),
      binding: VehicleAnalyticsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ACTIVITY_LOGS,
      page: () => const ActivityLogsView(),
      binding: ActivityLogsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ACCOUNT_SETTINGS,
      page: () => const AccountSettingsView(),
      binding: AccountSettingsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.CHANGE_PASSWORD,
      page: () => const ChangePasswordView(),
      binding: ChangePasswordBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.NOTIFICATION_SETTINGS,
      page: () => const NotificationSettingsView(),
      binding: NotificationSettingsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.HELP_SUPPORT,
      page: () => const HelpSupportView(),
      binding: HelpSupportBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.SUPPORT_HISTORY,
      page: () => const SupportHistoryView(),
      binding: SupportHistoryBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.PRIVACY_POLICY,
      page: () => const PrivacyPolicyView(),
      binding: PrivacyPolicyBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.TERMS_CONDITIONS,
      page: () => const TermsConditionsView(),
      binding: TermsConditionsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ADVERTISER_DASHBOARD,
      page: () => const AdvertiserDashboardView(),
      binding: AdvertiserDashboardBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.CREATE_CAMPAIGN,
      page: () => const CreateCampaignView(),
      binding: CreateCampaignBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.CAMPAIGN_DETAILS,
      page: () => const CampaignDetailsView(),
      binding: CampaignDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.RECORD_OFFLINE_PAYMENT,
      page: () => const RecordOfflinePaymentView(),
      binding: RecordOfflinePaymentBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.CAMPAIGN_ANALYTICS,
      page: () => const CampaignAnalyticsView(),
      binding: CampaignAnalyticsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ADVERTISER_LEADS,
      page: () => const AdvertiserLeadsView(),
      binding: AdvertiserLeadsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ADVERTISER_LEAD_DETAILS,
      page: () => const AdvertiserLeadDetailsView(),
      binding: AdvertiserLeadDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ADVERTISER_REPORTS,
      page: () => const AdvertiserReportsView(),
      binding: AdvertiserReportsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ADVERTISER_BILLING,
      page: () => const AdvertiserBillingView(),
      binding: AdvertiserBillingBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ADVERTISER_PROFILE,
      page: () => const AdvertiserProfileView(),
      binding: AdvertiserProfileBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ADVERTISER_EDIT_PROFILE,
      page: () => const AdvertiserEditProfileView(),
      binding: AdvertiserProfileBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ADVERTISER_CHANGE_PASSWORD,
      page: () => const AdvertiserChangePasswordView(),
      binding: AdvertiserChangePasswordBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ADVERTISER_NOTIFICATION_SETTINGS,
      page: () => const AdvertiserNotificationSettingsView(),
      binding: AdvertiserNotificationSettingsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ADVERTISER_HELP_SUPPORT,
      page: () => const AdvertiserHelpSupportView(),
      binding: AdvertiserHelpSupportBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ADVERTISER_RAISE_TICKET,
      page: () => const AdvertiserRaiseTicketView(),
      binding: AdvertiserHelpSupportBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ADVERTISER_SUPPORT_HISTORY,
      page: () => const AdvertiserSupportHistoryView(),
      binding: AdvertiserHelpSupportBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ADVERTISER_NOTIFICATIONS,
      page: () => const AdvertiserNotificationsView(),
      binding: AdvertiserNotificationsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.GOVERNMENT_DASHBOARD,
      page: () => const GovernmentDashboardView(),
      binding: GovernmentDashboardBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.GOVERNMENT_CREATE_CAMPAIGN,
      page: () => const GovCreateCampaignView(),
      binding: GovCreateCampaignBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.GOV_CAMPAIGN_DETAILS,
      page: () => const GovCampaignDetailsView(),
      binding: GovCampaignDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.GOV_EMERGENCY_DETAILS,
      page: () => const GovEmergencyDetailsView(),
      binding: GovEmergencyDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.GOV_EDIT_EMERGENCY,
      page: () => const GovEditEmergencyView(),
      binding: GovEditEmergencyBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.GOV_BILLING,
      page: () => const GovBillingInvoicesView(),
      binding: GovBillingInvoicesBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.GOV_COMPLIANCE_REPORTS,
      page: () => const GovComplianceReportsView(),
      binding: GovComplianceReportsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.GOV_LIVE_TRACKING,
      page: () => const GovLiveTrackingView(),
      binding: GovLiveTrackingBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.GOV_LEADS,
      page: () => const GovLeadsView(),
      binding: GovLeadsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.GOV_LEAD_DETAILS,
      page: () => const GovLeadDetailsView(),
      binding: GovLeadDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.GOV_HELP_SUPPORT,
      page: () => const GovHelpSupportView(),
      binding: GovHelpSupportBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.GOV_RAISE_TICKET,
      page: () => const GovRaiseTicketView(),
      binding: GovHelpSupportBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.GOV_SUPPORT_HISTORY,
      page: () => const GovSupportHistoryView(),
      binding: GovHelpSupportBinding(),
      transition: Transition.rightToLeft,
    ),

    //technician flow routes
    GetPage(
      name: Routes.TECHNICIAN_DASHBOARD,
      page: () => const TechnicianDashboardView(),
      binding: TechnicianDashboardBindings(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.TECHNICIAN_WORK_ORDERS,
      page: () => const TechWorkOrdersView(),
      binding: TechWorkOrdersBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.TECHNICIAN_WORK_ORDER_DETAILS,
      page: () => const TechWorkOrderDetailView(),
      binding: TechWorkOrderDetailBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.TECH_EDGE_SETUP,
      page: () => const TechEdgeSetupView(),
      binding: TechEdgeSetupBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.EDGE_DEVICE_DETAILS,
      page: () => const EdgeDeviceDetailView(),
      binding: EdgeDeviceDetailBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: '/dashboard',
      page: () => const HomeView(),
      binding: HomeBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.REGISTER_DISPLAY_DEVICE,
      page: () => const RegisterDeviceView(),
      binding: RegisterDeviceBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.HARDWARE_CONFIGURATION,
      page: () => const HardwareConfigurationView(),
      binding: HardwareConfigBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.GPS_INSTALLATION,
      page: () => const GpsInstallationView(),
      binding: GpsInstallationBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.DEVICE_DIAGNOSTICS,
      page: () => const DeviceDiagnosticsView(),
      binding: DeviceDiagnosticsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.HARDWARE_STATUS,
      page: () => const HardwareStatusView(),
      binding: HardwareStatusBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.CONNECTIVITY_TROUBLESHOOTING,
      page: () => const ConnectivityTroubleshootingView(),
      binding: ConnectivityTroubleshootingBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.ALERT_NOTIFICATION,
      page: () => const AlertsView(),
      binding: AlertsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.TECHNICIAN_PROFILE,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.TECHNICIAN_EDIT_PROFILE,
      page: () => const EditProfileView(),
      binding: EditProfileBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.TECHNICIAN_HELP_SUPPORT,
      page: () => const TechHelpSupportView(),
      binding: TechHelpSupportBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.TECHNICIAN_SUPPORT_HISTORY,
      page: () => const TechSupportHistoryView(),
      binding: TechSupportHistoryBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.TECHNICIAN_SUPPORT_TICKET_DETAILS,
      page: () => const TechTicketConversationView(),
      binding: TechTicketConversationBinding(),
      transition: Transition.rightToLeft,
    ),

    //Driver flow routes
    GetPage(
      name: Routes.DRIVER_DASHBOARD,
      page: () => const DriverDashboardView(),
      binding: DriverDashboardBindings(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.MY_ROUTE,
      page: () => const MyRouteView(),
      binding: MyRouteBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.DRIVER_NOTIFICATION,
      page: () => const NotificationsDriverView(),
      binding: NotificationsDriverBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.DRIVER_REPORT_INCIDENT,
      page: () => const IncidentDetailsView(),
      binding: ReportIncidentBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.DRIVER_SCHEDULE,
      page: () => const ScheduleView(),
      binding: ScheduleBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.DRIVER_INCIDENTS_LIST,
      page: () => const DriverIncidentsListView(),
      binding: DriverIncidentsListBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.DRIVER_INCIDENT_DETAILS,
      page: () => const DriverIncidentDetailView(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.DRIVER_PROFILE,
      page: () => const DriverProfileView(),
      binding: DriverProfileBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.DRIVER_EDIT_PROFILE,
      page: () => const DriverEditProfileView(),
      binding: DriverEditProfileBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.DRIVER_DOCUMENT,
      page: () => const DriverDocumentsView(),
      binding: DriverDocumentsBinding(),
    ),
    GetPage(
      name: Routes.DRIVER_HELP_SUPPORT,
      page: () => const DriverHelpSupportView(),
      binding: DriverHelpSupportBinding(),
    ),
    GetPage(
      name: Routes.DRIVER_SUPPORT_HISTORY,
      page: () => const DriverSupportHistoryView(),
      binding: DriverSupportHistoryBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.DRIVER_SUPPORT_TICKET_DETAILS,
      page: () => const DriverTicketConversationView(),
      binding: DriverTicketConversationBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.DRIVER_WORK_ORDERS,
      page: () => const DriverWorkOrdersView(),
      binding: DriverWorkOrdersBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.DRIVER_CREATE_WORK_ORDER,
      page: () => const DriverCreateWorkOrderView(),
      binding: DriverCreateWorkOrderBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.DRIVER_WORK_ORDER_DETAILS,
      page: () => const DriverWorkOrderDetailsView(),
      binding: DriverWorkOrderDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.DRIVER_COMPLETED_TRIPS,
      page: () => const DriverCompletedTripsView(),
      binding: DriverCompletedTripsBinding(),
      transition: Transition.rightToLeft,
    ),

    //Finance flow routes
    GetPage(
      name: Routes.FINANCE_DASHBOARD,
      page: () => const FinanceDashboardView(),
      binding: FinanceDashboardBindings(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FINANCE_SUBSCRIPTIONS,
      page: () => const SubscriptionsView(),
      binding: SubscriptionsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FINANCE_ONBOARD_TENANT,
      page: () => const OnboardTenantView(),
      binding: OnboardTenantBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FINANCE_INVOICE,
      page: () => const InvoiceView(),
      binding: InvoiceBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FINANCE_INVOICE_DETAILS,
      page: () => const InvoiceDetailsView(),
      binding: InvoiceDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FINANCE_CAMPAIGN_PAYMENTS,
      page: () => const CampaignPaymentsView(),
      binding: CampaignPaymentsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FINANCE_CAMPAIGN_PAYMENT_DETAILS,
      page: () => const CampaignPaymentDetailsView(),
      binding: CampaignPaymentDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.GENERATE_INVOICE,
      page: () => const GenerateInvoiceView(),
      binding: GenerateInvoiceBinding(),
    ),
    GetPage(
      name: Routes.PAYMENT_DETAIL,
      page: () => const PaymentDetailView(),
      binding: PaymentDetailBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.REVENUE_REPORTING,
      page: () => const RevenueReportingView(),
      binding: RevenueReportingBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.REPORT_DETAILS,
      page: () => const ReportDetailsView(),
      binding: ReportDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.GST_MANAGEMENT,
      page: () => const GSTManagementView(),
      binding: GSTManagementBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FINANCIAL_RECONCILIATION,
      page: () => const FinancialReconciliationView(),
      binding: FinancialReconciliationBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FINANCE_PAYMENTS,
      page: () => const FinancePaymentsView(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FINANCE_REPORTS,
      page: () => const FinanceReportsView(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FINANCE_NOTIFICATIONS,
      page: () => const FinanceNotificationsView(),
      binding: FinanceNotificationsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FINANCE_PROFILE,
      page: () => const FinanceProfileView(),
      binding: FinanceProfileBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FINANCE_EDIT_PROFILE,
      page: () => const FinanceEditProfileView(),
      binding: FinanceEditProfileBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FINANCE_SETTINGS,
      page: () => const FinanceSettingsView(),
      binding: FinanceSettingsBinding(),
      transition: Transition.rightToLeft,
    ),

    GetPage(
      name: Routes.FINANCE_NOTIFICATION_SETTINGS,
      page: () => const NotificationPreferencesView(),
      binding: NotificationPreferencesBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FINANCE_HELP_SUPPORT,
      page: () => const FinanceHelpSupportView(),
      binding: FinanceHelpSupportBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: Routes.FINANCE_RAISE_TICKET,
      page: () => const FinanceRaiseTicketView(),
      binding: FinanceRaiseTicketBinding(),
      transition: Transition.rightToLeft,
    ),
  ];
}
