class CalculatorCapability {
  double calculate(String expression) {
    return _ExpressionParser(expression).parse();
  }
}

class _ExpressionParser {
  final String _input;
  int _position = 0;

  _ExpressionParser(this._input);

  double parse() {
    final result = _parseExpression();
    _skipWhitespace();
    if (_position != _input.length) {
      throw FormatException('Unexpected character at position $_position.');
    }
    return result;
  }

  double _parseExpression() {
    var value = _parseTerm();
    while (true) {
      _skipWhitespace();
      if (_match('+')) {
        value += _parseTerm();
      } else if (_match('-')) {
        value -= _parseTerm();
      } else {
        return value;
      }
    }
  }

  double _parseTerm() {
    var value = _parseFactor();
    while (true) {
      _skipWhitespace();
      if (_match('*')) {
        value *= _parseFactor();
      } else if (_match('/')) {
        final divisor = _parseFactor();
        if (divisor == 0) {
          throw const FormatException('Division by zero.');
        }
        value /= divisor;
      } else {
        return value;
      }
    }
  }

  double _parseFactor() {
    _skipWhitespace();
    if (_match('+')) return _parseFactor();
    if (_match('-')) return -_parseFactor();
    if (_match('(')) {
      final value = _parseExpression();
      _skipWhitespace();
      if (!_match(')')) {
        throw const FormatException('Missing closing parenthesis.');
      }
      return value;
    }

    final start = _position;
    while (_position < _input.length &&
        RegExp(r'[0-9.]').hasMatch(_input[_position])) {
      _position++;
    }
    if (start == _position) {
      throw FormatException('Expected a number at position $_position.');
    }

    final value = double.tryParse(_input.substring(start, _position));
    if (value == null) {
      throw FormatException('Invalid number at position $start.');
    }
    return value;
  }

  bool _match(String character) {
    if (_position >= _input.length || _input[_position] != character) {
      return false;
    }
    _position++;
    return true;
  }

  void _skipWhitespace() {
    while (_position < _input.length &&
        _input[_position].trim().isEmpty) {
      _position++;
    }
  }
}