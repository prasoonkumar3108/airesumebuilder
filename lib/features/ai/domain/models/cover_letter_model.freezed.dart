// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cover_letter_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

CoverLetter _$CoverLetterFromJson(Map<String, dynamic> json) {
  return _CoverLetter.fromJson(json);
}

/// @nodoc
mixin _$CoverLetter {
  String get id => throw _privateConstructorUsedError;
  String get resumeId => throw _privateConstructorUsedError;
  String get companyName => throw _privateConstructorUsedError;
  String get jobTitle => throw _privateConstructorUsedError;
  String get recipientName => throw _privateConstructorUsedError;
  String get content => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Serializes this CoverLetter to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CoverLetter
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CoverLetterCopyWith<CoverLetter> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CoverLetterCopyWith<$Res> {
  factory $CoverLetterCopyWith(
    CoverLetter value,
    $Res Function(CoverLetter) then,
  ) = _$CoverLetterCopyWithImpl<$Res, CoverLetter>;
  @useResult
  $Res call({
    String id,
    String resumeId,
    String companyName,
    String jobTitle,
    String recipientName,
    String content,
    DateTime createdAt,
  });
}

/// @nodoc
class _$CoverLetterCopyWithImpl<$Res, $Val extends CoverLetter>
    implements $CoverLetterCopyWith<$Res> {
  _$CoverLetterCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CoverLetter
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? resumeId = null,
    Object? companyName = null,
    Object? jobTitle = null,
    Object? recipientName = null,
    Object? content = null,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            resumeId: null == resumeId
                ? _value.resumeId
                : resumeId // ignore: cast_nullable_to_non_nullable
                      as String,
            companyName: null == companyName
                ? _value.companyName
                : companyName // ignore: cast_nullable_to_non_nullable
                      as String,
            jobTitle: null == jobTitle
                ? _value.jobTitle
                : jobTitle // ignore: cast_nullable_to_non_nullable
                      as String,
            recipientName: null == recipientName
                ? _value.recipientName
                : recipientName // ignore: cast_nullable_to_non_nullable
                      as String,
            content: null == content
                ? _value.content
                : content // ignore: cast_nullable_to_non_nullable
                      as String,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$CoverLetterImplCopyWith<$Res>
    implements $CoverLetterCopyWith<$Res> {
  factory _$$CoverLetterImplCopyWith(
    _$CoverLetterImpl value,
    $Res Function(_$CoverLetterImpl) then,
  ) = __$$CoverLetterImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String resumeId,
    String companyName,
    String jobTitle,
    String recipientName,
    String content,
    DateTime createdAt,
  });
}

/// @nodoc
class __$$CoverLetterImplCopyWithImpl<$Res>
    extends _$CoverLetterCopyWithImpl<$Res, _$CoverLetterImpl>
    implements _$$CoverLetterImplCopyWith<$Res> {
  __$$CoverLetterImplCopyWithImpl(
    _$CoverLetterImpl _value,
    $Res Function(_$CoverLetterImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of CoverLetter
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? resumeId = null,
    Object? companyName = null,
    Object? jobTitle = null,
    Object? recipientName = null,
    Object? content = null,
    Object? createdAt = null,
  }) {
    return _then(
      _$CoverLetterImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        resumeId: null == resumeId
            ? _value.resumeId
            : resumeId // ignore: cast_nullable_to_non_nullable
                  as String,
        companyName: null == companyName
            ? _value.companyName
            : companyName // ignore: cast_nullable_to_non_nullable
                  as String,
        jobTitle: null == jobTitle
            ? _value.jobTitle
            : jobTitle // ignore: cast_nullable_to_non_nullable
                  as String,
        recipientName: null == recipientName
            ? _value.recipientName
            : recipientName // ignore: cast_nullable_to_non_nullable
                  as String,
        content: null == content
            ? _value.content
            : content // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$CoverLetterImpl implements _CoverLetter {
  const _$CoverLetterImpl({
    required this.id,
    required this.resumeId,
    this.companyName = '',
    this.jobTitle = '',
    this.recipientName = 'Hiring Manager',
    this.content = '',
    required this.createdAt,
  });

  factory _$CoverLetterImpl.fromJson(Map<String, dynamic> json) =>
      _$$CoverLetterImplFromJson(json);

  @override
  final String id;
  @override
  final String resumeId;
  @override
  @JsonKey()
  final String companyName;
  @override
  @JsonKey()
  final String jobTitle;
  @override
  @JsonKey()
  final String recipientName;
  @override
  @JsonKey()
  final String content;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'CoverLetter(id: $id, resumeId: $resumeId, companyName: $companyName, jobTitle: $jobTitle, recipientName: $recipientName, content: $content, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CoverLetterImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.resumeId, resumeId) ||
                other.resumeId == resumeId) &&
            (identical(other.companyName, companyName) ||
                other.companyName == companyName) &&
            (identical(other.jobTitle, jobTitle) ||
                other.jobTitle == jobTitle) &&
            (identical(other.recipientName, recipientName) ||
                other.recipientName == recipientName) &&
            (identical(other.content, content) || other.content == content) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    resumeId,
    companyName,
    jobTitle,
    recipientName,
    content,
    createdAt,
  );

  /// Create a copy of CoverLetter
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CoverLetterImplCopyWith<_$CoverLetterImpl> get copyWith =>
      __$$CoverLetterImplCopyWithImpl<_$CoverLetterImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CoverLetterImplToJson(this);
  }
}

abstract class _CoverLetter implements CoverLetter {
  const factory _CoverLetter({
    required final String id,
    required final String resumeId,
    final String companyName,
    final String jobTitle,
    final String recipientName,
    final String content,
    required final DateTime createdAt,
  }) = _$CoverLetterImpl;

  factory _CoverLetter.fromJson(Map<String, dynamic> json) =
      _$CoverLetterImpl.fromJson;

  @override
  String get id;
  @override
  String get resumeId;
  @override
  String get companyName;
  @override
  String get jobTitle;
  @override
  String get recipientName;
  @override
  String get content;
  @override
  DateTime get createdAt;

  /// Create a copy of CoverLetter
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CoverLetterImplCopyWith<_$CoverLetterImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
