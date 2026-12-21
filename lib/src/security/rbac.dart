/// Role-based access control definitions and brute-force login throttling.
final class Rbac {
  Rbac._();

  /// Minimum required length for staff passwords.
  static const passwordMinLength = 12;

  /// Lifetime of issued authentication sessions in hours.
  static const sessionHours = 8;

  /// Mapping from role identifier to granted permission strings.
  static const rolePermissions = <String, Set<String>>{
    'super_admin': {'*'},
    'station_admin': {
      'stations.read',
      'stations.manage',
      'stations.lock',
      'stations.unlock',
      'device.connect',
      'device.pair',
      'device.load',
      'device.bench',
      'device.start',
      'device.close',
      'device.wipe',
      'device.logs.read',
      'results.submit',
      'results.read',
    },
    'voter_officer': {
      'stations.read',
      'voters.read',
      'voters.enroll',
      'voters.manage',
      'device.connect',
      'device.logs.read',
    },
    'candidate_officer': {
      'stations.read',
      'candidates.manage',
      'device.logs.read',
    },
    'election_officer': {
      'stations.read',
      'device.connect',
      'device.close',
      'results.submit',
      'results.read',
      'analytics.read',
      'device.logs.read',
    },
    'auditor': {
      'stations.read',
      'results.read',
      'analytics.read',
      'audit.read',
      'device.logs.read',
    },
  };

  /// Human-readable display labels for each authority role.
  static const roleLabels = <String, String>{
    'super_admin': 'Super Administrator',
    'station_admin': 'Station Administrator',
    'voter_officer': 'Voter Registration Officer',
    'candidate_officer': 'Candidate Management Officer',
    'election_officer': 'Election Officer',
    'auditor': 'Read-only Auditor',
  };

  /// Returns `true` if [role] grants [permission].
  static bool hasPermission(String role, String permission) {
    final perms = rolePermissions[role];
    if (perms == null) return false;
    return perms.contains('*') || perms.contains(permission);
  }

  /// Returns sorted permission identifiers granted to [role].
  static List<String> permissionsFor(String role) {
    final perms = rolePermissions[role];
    if (perms == null) return const [];
    return perms.toList()..sort();
  }
}

/// Authenticated staff user identity attached to a verified session.
final class AuthUser {
  /// Creates an [AuthUser] for [username] and [role].
  const AuthUser({required this.username, required this.role});

  /// Unique lowercase staff username.
  final String username;

  /// Assigned RBAC role identifier.
  final String role;

  /// Display label for [role].
  String get roleLabel => Rbac.roleLabels[role] ?? role;
}

/// Sliding-window + lockout rate limiter for authentication endpoints.
final class LoginRateLimiter {
  /// Creates a rate limiter enforcing [maxAttempts] before [lockoutDuration].
  LoginRateLimiter({
    this.maxAttempts = 5,
    this.lockoutDuration = const Duration(minutes: 5),
  });

  /// Maximum consecutive failed attempts allowed before locking out.
  final int maxAttempts;

  /// Duration for which a locked key remains blocked.
  final Duration lockoutDuration;

  final Map<String, _AttemptRecord> _attempts = {};

  /// Returns remaining lockout seconds if [key] is locked, or `null`.
  int? lockedSecondsRemaining(String key) {
    final rec = _attempts[key];
    if (rec == null) return null;
    final lockedUntil = rec.lockedUntil;
    if (lockedUntil == null) return null;
    final now = DateTime.now().toUtc();
    if (now.isBefore(lockedUntil)) {
      return lockedUntil.difference(now).inSeconds + 1;
    }
    _attempts.remove(key);
    return null;
  }

  /// Records a failed login attempt for [key] and locks it if threshold met.
  void recordFailure(String key) {
    final now = DateTime.now().toUtc();
    final rec = _attempts[key];
    if (rec == null ||
        now.difference(rec.firstAttemptAt) > const Duration(minutes: 15)) {
      _attempts[key] = _AttemptRecord(count: 1, firstAttemptAt: now);
      return;
    }
    final nextCount = rec.count + 1;
    DateTime? lockedUntil;
    if (nextCount >= maxAttempts) {
      lockedUntil = now.add(lockoutDuration);
    }
    _attempts[key] = _AttemptRecord(
      count: nextCount,
      firstAttemptAt: rec.firstAttemptAt,
      lockedUntil: lockedUntil,
    );
  }

  /// Clears recorded failure history for [key] after a successful login.
  void recordSuccess(String key) {
    _attempts.remove(key);
  }
}

final class _AttemptRecord {
  _AttemptRecord({
    required this.count,
    required this.firstAttemptAt,
    this.lockedUntil,
  });

  final int count;
  final DateTime firstAttemptAt;
  final DateTime? lockedUntil;
}
