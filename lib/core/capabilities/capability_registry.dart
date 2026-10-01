import 'package:imrabo/core/capabilities/capability_type.dart';

import 'capability.dart';
import 'capability_definition.dart';

class CapabilityRegistry {
  final Map<String, Capability> _capabilities = {};

  void register(Capability capability) {
    final id = capability.definition.id;

    if (_capabilities.containsKey(id)) {
      throw StateError(
        'Capability already registered: $id',
      );
    }

    _capabilities[id] = capability;
  }

  void registerAll(
    Iterable<Capability> capabilities,
  ) {
    for (final capability in capabilities) {
      register(capability);
    }
  }

  void unregister(String capabilityId) {
    _capabilities.remove(capabilityId);
  }

  Capability? get(String capabilityId) {
    return _capabilities[capabilityId];
  }

  Capability require(String capabilityId) {
    final capability = get(capabilityId);

    if (capability == null) {
      throw StateError(
        'Capability not found: $capabilityId',
      );
    }

    return capability;
  }

  bool contains(String capabilityId) {
    return _capabilities.containsKey(capabilityId);
  }

  List<Capability> get all {
    return List.unmodifiable(
      _capabilities.values,
    );
  }

  List<CapabilityDefinition> get definitions {
    return List.unmodifiable(
      _capabilities.values
          .map((capability) => capability.definition)
          .toList(),
    );
  }

  List<Capability> getByType(
    CapabilityType type,
  ) {
    return List.unmodifiable(
      _capabilities.values.where(
        (capability) =>
            capability.definition.type == type,
      ),
    );
  }

  void clear() {
    _capabilities.clear();
  }

  int get length => _capabilities.length;

  bool get isEmpty => _capabilities.isEmpty;

  bool get isNotEmpty => _capabilities.isNotEmpty;
}