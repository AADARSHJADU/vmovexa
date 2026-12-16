import 'package:vmovexa/app/widgets/app_logout_dialog.dart';

/// Shows the Fleet Operator logout confirmation dialog and invokes [onConfirm] when confirmed.
void showFleetOpLogoutConfirmDialog(Future<void> Function() onConfirm) =>
    showAppLogoutConfirmDialog(onConfirm);

/// Clears Fleet Operator authentication state and navigates to the login screen.
Future<void> performFleetOpLogout() => performAppLogout();
