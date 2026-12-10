enum ConnectorType {
  mcp,
  api,
  builtin;

  static ConnectorType parse(Object? value) {
    switch (value) {
      case 'mcp':
        return ConnectorType.mcp;
      case 'api':
        return ConnectorType.api;
      case 'builtin':
        return ConnectorType.builtin;
      default:
        throw FormatException('Unsupported connector type: $value');
    }
  }

  String toJson() => name;
}

enum ConnectorAuthType {
  none,
  bearer,
  apiKey,
  oauth2,
  basic,
  custom;

  static ConnectorAuthType parse(Object? value) {
    switch (value) {
      case null:
      case 'none':
        return ConnectorAuthType.none;
      case 'bearer':
        return ConnectorAuthType.bearer;
      case 'apiKey':
        return ConnectorAuthType.apiKey;
      case 'oauth2':
        return ConnectorAuthType.oauth2;
      case 'basic':
        return ConnectorAuthType.basic;
      case 'custom':
        return ConnectorAuthType.custom;
      default:
        throw FormatException('Unsupported authentication type: $value');
    }
  }

  String toJson() => name;
}
