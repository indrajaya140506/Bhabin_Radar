abstract final class RegistrationEmail {
  static final _hiddenCharacters = RegExp(r'[\u200B-\u200D\uFEFF]');
  static final _localPart = RegExp(
    r"""^[A-Za-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\.[A-Za-z0-9!#$%&'*+/=?^_`{|}~-]+)*$""",
  );
  static final _domainLabel = RegExp(r'^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$');
  static final _topLevelDomain = RegExp(r'^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$');

  static String normalize(String email) {
    return email.trim().replaceAll(_hiddenCharacters, '').toLowerCase();
  }

  static String? validationError(String? value) {
    if (value == null || normalize(value).isEmpty) {
      return 'Email wajib diisi';
    }

    final normalized = normalize(value);
    if (normalized.length > 254) {
      return 'Format email tidak valid';
    }

    final atIndex = normalized.indexOf('@');
    if (atIndex <= 0 || atIndex != normalized.lastIndexOf('@')) {
      return 'Format email tidak valid';
    }

    final localPart = normalized.substring(0, atIndex);
    final domain = normalized.substring(atIndex + 1);
    if (localPart.length > 64 || !_localPart.hasMatch(localPart)) {
      return 'Format email tidak valid';
    }

    final domainLabels = domain.split('.');
    if (domain.length > 253 ||
        domainLabels.length < 2 ||
        domainLabels.any(
          (label) => label.length > 63 || !_domainLabel.hasMatch(label),
        ) ||
        domainLabels.last.length < 2 ||
        !_topLevelDomain.hasMatch(domainLabels.last)) {
      return 'Format email tidak valid';
    }

    if (normalized == 'test@gmail.com') {
      return 'Alamat email uji tidak dapat digunakan.';
    }

    if (domain == 'example.com' ||
        domain.endsWith('.example.com') ||
        const [
          'test',
          'local',
          'invalid',
        ].any((suffix) => domain == suffix || domain.endsWith('.$suffix'))) {
      return 'Domain email uji/cadangan tidak dapat digunakan.';
    }

    if (domain == 'gmail.com' && localPart.length < 6) {
      return 'Username @gmail.com minimal 6 karakter.';
    }

    return null;
  }
}
