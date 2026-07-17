// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'interview_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

InterviewQuestion _$InterviewQuestionFromJson(Map<String, dynamic> json) {
  return _InterviewQuestion.fromJson(json);
}

/// @nodoc
mixin _$InterviewQuestion {
  String get question => throw _privateConstructorUsedError;
  String get answer => throw _privateConstructorUsedError;

  /// Serializes this InterviewQuestion to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of InterviewQuestion
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $InterviewQuestionCopyWith<InterviewQuestion> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $InterviewQuestionCopyWith<$Res> {
  factory $InterviewQuestionCopyWith(
    InterviewQuestion value,
    $Res Function(InterviewQuestion) then,
  ) = _$InterviewQuestionCopyWithImpl<$Res, InterviewQuestion>;
  @useResult
  $Res call({String question, String answer});
}

/// @nodoc
class _$InterviewQuestionCopyWithImpl<$Res, $Val extends InterviewQuestion>
    implements $InterviewQuestionCopyWith<$Res> {
  _$InterviewQuestionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of InterviewQuestion
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? question = null, Object? answer = null}) {
    return _then(
      _value.copyWith(
            question: null == question
                ? _value.question
                : question // ignore: cast_nullable_to_non_nullable
                      as String,
            answer: null == answer
                ? _value.answer
                : answer // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$InterviewQuestionImplCopyWith<$Res>
    implements $InterviewQuestionCopyWith<$Res> {
  factory _$$InterviewQuestionImplCopyWith(
    _$InterviewQuestionImpl value,
    $Res Function(_$InterviewQuestionImpl) then,
  ) = __$$InterviewQuestionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String question, String answer});
}

/// @nodoc
class __$$InterviewQuestionImplCopyWithImpl<$Res>
    extends _$InterviewQuestionCopyWithImpl<$Res, _$InterviewQuestionImpl>
    implements _$$InterviewQuestionImplCopyWith<$Res> {
  __$$InterviewQuestionImplCopyWithImpl(
    _$InterviewQuestionImpl _value,
    $Res Function(_$InterviewQuestionImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of InterviewQuestion
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? question = null, Object? answer = null}) {
    return _then(
      _$InterviewQuestionImpl(
        question: null == question
            ? _value.question
            : question // ignore: cast_nullable_to_non_nullable
                  as String,
        answer: null == answer
            ? _value.answer
            : answer // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$InterviewQuestionImpl implements _InterviewQuestion {
  const _$InterviewQuestionImpl({this.question = '', this.answer = ''});

  factory _$InterviewQuestionImpl.fromJson(Map<String, dynamic> json) =>
      _$$InterviewQuestionImplFromJson(json);

  @override
  @JsonKey()
  final String question;
  @override
  @JsonKey()
  final String answer;

  @override
  String toString() {
    return 'InterviewQuestion(question: $question, answer: $answer)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$InterviewQuestionImpl &&
            (identical(other.question, question) ||
                other.question == question) &&
            (identical(other.answer, answer) || other.answer == answer));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, question, answer);

  /// Create a copy of InterviewQuestion
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$InterviewQuestionImplCopyWith<_$InterviewQuestionImpl> get copyWith =>
      __$$InterviewQuestionImplCopyWithImpl<_$InterviewQuestionImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$InterviewQuestionImplToJson(this);
  }
}

abstract class _InterviewQuestion implements InterviewQuestion {
  const factory _InterviewQuestion({
    final String question,
    final String answer,
  }) = _$InterviewQuestionImpl;

  factory _InterviewQuestion.fromJson(Map<String, dynamic> json) =
      _$InterviewQuestionImpl.fromJson;

  @override
  String get question;
  @override
  String get answer;

  /// Create a copy of InterviewQuestion
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$InterviewQuestionImplCopyWith<_$InterviewQuestionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

InterviewResponse _$InterviewResponseFromJson(Map<String, dynamic> json) {
  return _InterviewResponse.fromJson(json);
}

/// @nodoc
mixin _$InterviewResponse {
  List<InterviewQuestion> get questions => throw _privateConstructorUsedError;

  /// Serializes this InterviewResponse to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of InterviewResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $InterviewResponseCopyWith<InterviewResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $InterviewResponseCopyWith<$Res> {
  factory $InterviewResponseCopyWith(
    InterviewResponse value,
    $Res Function(InterviewResponse) then,
  ) = _$InterviewResponseCopyWithImpl<$Res, InterviewResponse>;
  @useResult
  $Res call({List<InterviewQuestion> questions});
}

/// @nodoc
class _$InterviewResponseCopyWithImpl<$Res, $Val extends InterviewResponse>
    implements $InterviewResponseCopyWith<$Res> {
  _$InterviewResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of InterviewResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? questions = null}) {
    return _then(
      _value.copyWith(
            questions: null == questions
                ? _value.questions
                : questions // ignore: cast_nullable_to_non_nullable
                      as List<InterviewQuestion>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$InterviewResponseImplCopyWith<$Res>
    implements $InterviewResponseCopyWith<$Res> {
  factory _$$InterviewResponseImplCopyWith(
    _$InterviewResponseImpl value,
    $Res Function(_$InterviewResponseImpl) then,
  ) = __$$InterviewResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({List<InterviewQuestion> questions});
}

/// @nodoc
class __$$InterviewResponseImplCopyWithImpl<$Res>
    extends _$InterviewResponseCopyWithImpl<$Res, _$InterviewResponseImpl>
    implements _$$InterviewResponseImplCopyWith<$Res> {
  __$$InterviewResponseImplCopyWithImpl(
    _$InterviewResponseImpl _value,
    $Res Function(_$InterviewResponseImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of InterviewResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? questions = null}) {
    return _then(
      _$InterviewResponseImpl(
        questions: null == questions
            ? _value._questions
            : questions // ignore: cast_nullable_to_non_nullable
                  as List<InterviewQuestion>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$InterviewResponseImpl implements _InterviewResponse {
  const _$InterviewResponseImpl({
    final List<InterviewQuestion> questions = const [],
  }) : _questions = questions;

  factory _$InterviewResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$InterviewResponseImplFromJson(json);

  final List<InterviewQuestion> _questions;
  @override
  @JsonKey()
  List<InterviewQuestion> get questions {
    if (_questions is EqualUnmodifiableListView) return _questions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_questions);
  }

  @override
  String toString() {
    return 'InterviewResponse(questions: $questions)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$InterviewResponseImpl &&
            const DeepCollectionEquality().equals(
              other._questions,
              _questions,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_questions));

  /// Create a copy of InterviewResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$InterviewResponseImplCopyWith<_$InterviewResponseImpl> get copyWith =>
      __$$InterviewResponseImplCopyWithImpl<_$InterviewResponseImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$InterviewResponseImplToJson(this);
  }
}

abstract class _InterviewResponse implements InterviewResponse {
  const factory _InterviewResponse({final List<InterviewQuestion> questions}) =
      _$InterviewResponseImpl;

  factory _InterviewResponse.fromJson(Map<String, dynamic> json) =
      _$InterviewResponseImpl.fromJson;

  @override
  List<InterviewQuestion> get questions;

  /// Create a copy of InterviewResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$InterviewResponseImplCopyWith<_$InterviewResponseImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
