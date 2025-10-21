import 'package:english_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/auth_provider.dart';
import '../services/login_history_service.dart';
import '../models/login_history_model.dart';
import '../utils/environment_config.dart';

class LoginHistoryScreen extends StatefulWidget {
  const LoginHistoryScreen({super.key});

  @override
  State<LoginHistoryScreen> createState() => _LoginHistoryScreenState();
}

class _LoginHistoryScreenState extends State<LoginHistoryScreen> {
  late LoginHistoryService _loginHistoryService;
  bool _isLoading = true;
  String? _errorMessage;
  List<LoginHistoryItem> _loginHistory = [];

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    _loginHistoryService = LoginHistoryService(
      baseUrl: EnvironmentConfig.fullApiUrl,
      getAccessToken: () => authProvider.token ?? '',
    );
    _loadLoginHistory();
  }

  Future<void> _loadLoginHistory() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _loginHistoryService.getLoginHistory();
      setState(() {
        _loginHistory = response.loginHistory;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
  }

  String _getDeviceInfo(LoginHistoryItem item) {
    if (item.deviceInfo != null && item.deviceInfo!.isNotEmpty) {
      return item.deviceInfo!;
    }
    if (item.userAgent != null && item.userAgent!.isNotEmpty) {
      // Extract basic info from user agent
      if (item.userAgent!.contains('Android')) {
        return 'Android Device';
      } else if (item.userAgent!.contains('iOS')) {
        return 'iOS Device';
      } else if (item.userAgent!.contains('Windows')) {
        return 'Windows Device';
      } else if (item.userAgent!.contains('Macintosh')) {
        return 'Mac Device';
      } else if (item.userAgent!.contains('Linux')) {
        return 'Linux Device';
      }
      return 'Unknown Device';
    }
    return 'Unknown Device';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.loginHistory),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 60, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(
              l10n.error,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(_errorMessage!),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadLoginHistory,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.retry),
            ),
          ],
        ),
      );
    }

    if (_loginHistory.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 60, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              l10n.noLoginHistory,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadLoginHistory,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _loginHistory.length,
        itemBuilder: (context, index) {
          final item = _loginHistory[index];
          return _buildLoginHistoryCard(item, l10n);
        },
      ),
    );
  }

  Widget _buildLoginHistoryCard(LoginHistoryItem item, AppLocalizations l10n) {
    final isCurrentSession = item.isCurrentSession;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isCurrentSession
            ? BorderSide(color: Colors.green.shade400, width: 2)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isCurrentSession ? Icons.check_circle : Icons.history,
                  color: isCurrentSession ? Colors.green : Colors.blue,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatDateTime(item.loginDate),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (isCurrentSession)
                        Text(
                          l10n.currentSession,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.green.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.devices, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _getDeviceInfo(item),
                    style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
