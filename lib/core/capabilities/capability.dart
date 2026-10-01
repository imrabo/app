import 'capability_definition.dart';
import 'capability_result.dart';

abstract interface class Capability {
  CapabilityDefinition get definition;

  Future<CapabilityResult> execute(
    Map<String, dynamic> arguments,
  );
}