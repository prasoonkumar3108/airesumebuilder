// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ats_analysis_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

AtsAnalysis _$AtsAnalysisFromJson(Map<String, dynamic> json) {
  return _AtsAnalysis.fromJson(json);
}

/// @nodoc
mixin _$AtsAnalysis {
  int get score => throw _privateConstructorUsedError;
  List<String> get missingKeywords => throw _privateConstructorUsedError;
  List<String> get suggestions => throw _privateConstructorUsedError;
  List<String> get weakAreas => throw _privateConstructorUsedError;
  List<String> get strongAreas => throw _privateConstructorUsedError;

  /// Serializes this AtsAnalysis to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AtsAnalysis
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AtsAnalysisCopyWith<AtsAnalysis> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AtsAnalysisCopyWith<$Res> {
  factory $AtsAnalysisCopyWith(
    AtsAnalysis value,
    $Res Function(AtsAnalysis) then,
  ) = _$AtsAnalysisCopyWithImpl<$Res, AtsAnalysis>;
  @useResult
  $Res call({
    int score,
    List<String> missingKeywords,
    List<String> suggestions,
    List<String> weakAreas,
    List<String> strongAreas,
  });
}

/// @nodoc
class _$AtsAnalysisCopyWithImpl<$Res, $Val extends AtsAnalysis>
    implements $AtsAnalysisCopyWith<$Res> {
  _$AtsAnalysisCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AtsAnalysis
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? score = null,
    Object? missingKeywords = null,
    Object? suggestions = null,
    Object? weakAreas = null,
    Object? strongAreas = null,
  }) {
    return _then(
      _value.copyWith(
            score: null == score
                ? _value.score
                : score // ignore: cast_nullable_to_non_nullable
                      as int,
            missingKeywords: null == missingKeywords
                ? _value.missingKeywords
                : missingKeywords // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            suggestions: null == suggestions
                ? _value.suggestions
                : suggestions // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            weakAreas: null == weakAreas
                ? _value.weakAreas
                : weakAreas // ignore: cast_nullable_to_non_nullable
                      as List<String>,
            strongAreas: null == strongAreas
                ? _value.strongAreas
                : strongAreas // ignore: cast_nullable_to_non_nullable
                      as List<String>,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$AtsAnalysisImplCopyWith<$Res>
    implements $AtsAnalysisCopyWith<$Res> {
  factory _$$AtsAnalysisImplCopyWith(
    _$AtsAnalysisImpl value,
    $Res Function(_$AtsAnalysisImpl) then,
  ) = __$$AtsAnalysisImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    int score,
    List<String> missingKeywords,
    List<String> suggestions,
    List<String> weakAreas,
    List<String> strongAreas,
  });
}

/// @nodoc
class __$$AtsAnalysisImplCopyWithImpl<$Res>
    extends _$AtsAnalysisCopyWithImpl<$Res, _$AtsAnalysisImpl>
    implements _$$AtsAnalysisImplCopyWith<$Res> {
  __$$AtsAnalysisImplCopyWithImpl(
    _$AtsAnalysisImpl _value,
    $Res Function(_$AtsAnalysisImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AtsAnalysis
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? score = null,
    Object? missingKeywords = null,
    Object? suggestions = null,
    Object? weakAreas = null,
    Object? strongAreas = null,
  }) {
    return _then(
      _$AtsAnalysisImpl(
        score: null == score
            ? _value.score
            : score // ignore: cast_nullable_to_non_nullable
                  as int,
        missingKeywords: null == missingKeywords
            ? _value._missingKeywords
            : missingKeywords // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        suggestions: null == suggestions
            ? _value._suggestions
            : suggestions // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        weakAreas: null == weakAreas
            ? _value._weakAreas
            : weakAreas // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        strongAreas: null == strongAreas
            ? _value._strongAreas
            : strongAreas // ignore: cast_nullable_to_non_nullable
                  as List<String>,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$AtsAnalysisImpl implements _AtsAnalysis {
  const _$AtsAnalysisImpl({
    this.score = 0,
    final List<String> missingKeywords = const [],
    final List<String> suggestions = const [],
    final List<String> weakAreas = const [],
    final List<String> strongAreas = const [],
  }) : _missingKeywords = missingKeywords,
       _suggestions = suggestions,
       _weakAreas = weakAreas,
       _strongAreas = strongAreas;

  factory _$AtsAnalysisImpl.fromJson(Map<String, dynamic> json) =>
      _$$AtsAnalysisImplFromJson(json);

  @override
  @JsonKey()
  final int score;
  final List<String> _missingKeywords;
  @override
  @JsonKey()
  List<String> get missingKeywords {
    if (_missingKeywords is EqualUnmodifiableListView) return _missingKeywords;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_missingKeywords);
  }

  final List<String> _suggestions;
  @override
  @JsonKey()
  List<String> get suggestions {
    if (_suggestions is EqualUnmodifiableListView) return _suggestions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_suggestions);
  }

  final List<String> _weakAreas;
  @override
  @JsonKey()
  List<String> get weakAreas {
    if (_weakAreas is EqualUnmodifiableListView) return _weakAreas;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_weakAreas);
  }

  final List<String> _strongAreas;
  @override
  @JsonKey()
  List<String> get strongAreas {
    if (_strongAreas is EqualUnmodifiableListView) return _strongAreas;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_strongAreas);
  }

  @override
  String toString() {
    return 'AtsAnalysis(score: $score, missingKeywords: $missingKeywords, suggestions: $suggestions, weakAreas: $weakAreas, strongAreas: $strongAreas)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AtsAnalysisImpl &&
            (identical(other.score, score) || other.score == score) &&
            const DeepCollectionEquality().equals(
              other._missingKeywords,
              _missingKeywords,
            ) &&
            const DeepCollectionEquality().equals(
              other._suggestions,
              _suggestions,
            ) &&
            const DeepCollectionEquality().equals(
              other._weakAreas,
              _weakAreas,
            ) &&
            const DeepCollectionEquality().equals(
              other._strongAreas,
              _strongAreas,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    score,
    const DeepCollectionEquality().hash(_missingKeywords),
    const DeepCollectionEquality().hash(_suggestions),
    const DeepCollectionEquality().hash(_weakAreas),
    const DeepCollectionEquality().hash(_strongAreas),
  );

  /// Create a copy of AtsAnalysis
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AtsAnalysisImplCopyWith<_$AtsAnalysisImpl> get copyWith =>
      __$$AtsAnalysisImplCopyWithImpl<_$AtsAnalysisImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$AtsAnalysisImplToJson(this);
  }
}

abstract class _AtsAnalysis implements AtsAnalysis {
  const factory _AtsAnalysis({
    final int score,
    final List<String> missingKeywords,
    final List<String> suggestions,
    final List<String> weakAreas,
    final List<String> strongAreas,
  }) = _$AtsAnalysisImpl;

  factory _AtsAnalysis.fromJson(Map<String, dynamic> json) =
      _$AtsAnalysisImpl.fromJson;

  @override
  int get score;
  @override
  List<String> get missingKeywords;
  @override
  List<String> get suggestions;
  @override
  List<String> get weakAreas;
  @override
  List<String> get strongAreas;

  /// Create a copy of AtsAnalysis
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AtsAnalysisImplCopyWith<_$AtsAnalysisImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
