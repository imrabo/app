class InstallablePermission {
  final String id;
  final String name;
  final String description;
  final bool required;
  final bool granted;

  const InstallablePermission({
    required this.id,
    required this.name,
    required this.description,
    required this.required,
    required this.granted,
  });
}