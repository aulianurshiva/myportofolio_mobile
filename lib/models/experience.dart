import 'package:json_annotation/json_annotation.dart';

part 'experience.g.dart';

/// Experience portofolio yang disinkronkan dengan Django REST Framework API.
@JsonSerializable(fieldRename: FieldRename.snake)
class Experience {
  const Experience({
    this.id,
    required this.title,
    required this.description,
    this.thumbnail,
    required this.startedAt,
    this.endedAt,
    this.isOngoing = false,
    this.starCount = 0,
    this.isStarred = false,
  });

  factory Experience.fromJson(Map<String, dynamic> json) =>
      _$ExperienceFromJson(json);

  /// UUID dibuat oleh server, jadi tidak ikut dikirim saat POST.
  @JsonKey(includeToJson: false)
  final String? id;

  final String title;

  final String description;

  /// Opsional: null kalau tidak ada thumbnail.
  final String? thumbnail;

  final DateTime startedAt;

  /// Null berarti masih berlangsung.
  final DateTime? endedAt;

  /// Dihitung server, hanya dibaca.
  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isOngoing;

  /// Dihitung server, hanya dibaca.
  @JsonKey(includeToJson: false, defaultValue: 0)
  final int starCount;

  /// Dihitung server, hanya dibaca.
  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isStarred;

  Map<String, dynamic> toJson() => _$ExperienceToJson(this);
}
