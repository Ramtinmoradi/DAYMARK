import 'package:equatable/equatable.dart';

class SubtaskEntity extends Equatable {
  const SubtaskEntity({
    required this.id,
    required this.title,
    required this.isDone,
  });

  final String id;
  final String title;
  final bool isDone;

  SubtaskEntity copyWith({
    String? id,
    String? title,
    bool? isDone,
  }) {
    return SubtaskEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
    );
  }

  @override
  List<Object?> get props => [id, title, isDone];
}
