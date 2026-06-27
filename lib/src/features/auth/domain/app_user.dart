import 'package:equatable/equatable.dart';

class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.email,
    required this.name,
    this.photoUrl,
    this.isDemo = false,
  });

  final String id;
  final String email;
  final String name;
  final String? photoUrl;
  final bool isDemo;

  @override
  List<Object?> get props => [id, email, name, photoUrl, isDemo];
}
