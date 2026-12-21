sealed class SettingsChange {
  const SettingsChange();
}

sealed class SettingsKeyChange extends SettingsChange {
  const SettingsKeyChange(this.key);

  final String key;
}

final class SettingsBoolChange extends SettingsKeyChange {
  const SettingsBoolChange(super.key, this.value);

  final bool value;
}

final class SettingsIntChange extends SettingsKeyChange {
  const SettingsIntChange(super.key, this.value);

  final int value;
}

final class SettingsDoubleChange extends SettingsKeyChange {
  const SettingsDoubleChange(super.key, this.value);

  final double value;
}

final class SettingsStringChange extends SettingsKeyChange {
  const SettingsStringChange(super.key, this.value);

  final String value;
}

final class SettingsStringListChange extends SettingsKeyChange {
  const SettingsStringListChange(super.key, this.value);

  final List<String> value;
}

final class SettingsRemoveChange extends SettingsKeyChange {
  const SettingsRemoveChange(super.key);
}

final class SettingsClearChange extends SettingsChange {
  const SettingsClearChange();
}

extension SettingsChangeStreamX on Stream<SettingsChange> {
  Stream<SettingsChange> forKey(String key) => where(
    (change) => switch (change) {
      SettingsClearChange() => true,
      SettingsKeyChange(key: final changeKey) => changeKey == key,
    },
  );
}
