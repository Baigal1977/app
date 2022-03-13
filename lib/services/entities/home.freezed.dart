// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target

part of 'home.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more informations: https://github.com/rrousselGit/freezed#custom-getters-and-methods');

HomeResponse _$HomeResponseFromJson(Map<String, dynamic> json) {
  return _HomeResponse.fromJson(json);
}

/// @nodoc
class _$HomeResponseTearOff {
  const _$HomeResponseTearOff();

  _HomeResponse call(
      {String name = 'GerKaraoke',
      List<String> sliders = const [],
      required HomeSongs songs,
      List<HomeSinger> singers = const []}) {
    return _HomeResponse(
      name: name,
      sliders: sliders,
      songs: songs,
      singers: singers,
    );
  }

  HomeResponse fromJson(Map<String, Object?> json) {
    return HomeResponse.fromJson(json);
  }
}

/// @nodoc
const $HomeResponse = _$HomeResponseTearOff();

/// @nodoc
mixin _$HomeResponse {
  String get name => throw _privateConstructorUsedError;
  List<String> get sliders => throw _privateConstructorUsedError;
  HomeSongs get songs => throw _privateConstructorUsedError;
  List<HomeSinger> get singers => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $HomeResponseCopyWith<HomeResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HomeResponseCopyWith<$Res> {
  factory $HomeResponseCopyWith(
          HomeResponse value, $Res Function(HomeResponse) then) =
      _$HomeResponseCopyWithImpl<$Res>;
  $Res call(
      {String name,
      List<String> sliders,
      HomeSongs songs,
      List<HomeSinger> singers});

  $HomeSongsCopyWith<$Res> get songs;
}

/// @nodoc
class _$HomeResponseCopyWithImpl<$Res> implements $HomeResponseCopyWith<$Res> {
  _$HomeResponseCopyWithImpl(this._value, this._then);

  final HomeResponse _value;
  // ignore: unused_field
  final $Res Function(HomeResponse) _then;

  @override
  $Res call({
    Object? name = freezed,
    Object? sliders = freezed,
    Object? songs = freezed,
    Object? singers = freezed,
  }) {
    return _then(_value.copyWith(
      name: name == freezed
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      sliders: sliders == freezed
          ? _value.sliders
          : sliders // ignore: cast_nullable_to_non_nullable
              as List<String>,
      songs: songs == freezed
          ? _value.songs
          : songs // ignore: cast_nullable_to_non_nullable
              as HomeSongs,
      singers: singers == freezed
          ? _value.singers
          : singers // ignore: cast_nullable_to_non_nullable
              as List<HomeSinger>,
    ));
  }

  @override
  $HomeSongsCopyWith<$Res> get songs {
    return $HomeSongsCopyWith<$Res>(_value.songs, (value) {
      return _then(_value.copyWith(songs: value));
    });
  }
}

/// @nodoc
abstract class _$HomeResponseCopyWith<$Res>
    implements $HomeResponseCopyWith<$Res> {
  factory _$HomeResponseCopyWith(
          _HomeResponse value, $Res Function(_HomeResponse) then) =
      __$HomeResponseCopyWithImpl<$Res>;
  @override
  $Res call(
      {String name,
      List<String> sliders,
      HomeSongs songs,
      List<HomeSinger> singers});

  @override
  $HomeSongsCopyWith<$Res> get songs;
}

/// @nodoc
class __$HomeResponseCopyWithImpl<$Res> extends _$HomeResponseCopyWithImpl<$Res>
    implements _$HomeResponseCopyWith<$Res> {
  __$HomeResponseCopyWithImpl(
      _HomeResponse _value, $Res Function(_HomeResponse) _then)
      : super(_value, (v) => _then(v as _HomeResponse));

  @override
  _HomeResponse get _value => super._value as _HomeResponse;

  @override
  $Res call({
    Object? name = freezed,
    Object? sliders = freezed,
    Object? songs = freezed,
    Object? singers = freezed,
  }) {
    return _then(_HomeResponse(
      name: name == freezed
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      sliders: sliders == freezed
          ? _value.sliders
          : sliders // ignore: cast_nullable_to_non_nullable
              as List<String>,
      songs: songs == freezed
          ? _value.songs
          : songs // ignore: cast_nullable_to_non_nullable
              as HomeSongs,
      singers: singers == freezed
          ? _value.singers
          : singers // ignore: cast_nullable_to_non_nullable
              as List<HomeSinger>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$_HomeResponse implements _HomeResponse {
  const _$_HomeResponse(
      {this.name = 'GerKaraoke',
      this.sliders = const [],
      required this.songs,
      this.singers = const []});

  factory _$_HomeResponse.fromJson(Map<String, dynamic> json) =>
      _$$_HomeResponseFromJson(json);

  @JsonKey()
  @override
  final String name;
  @JsonKey()
  @override
  final List<String> sliders;
  @override
  final HomeSongs songs;
  @JsonKey()
  @override
  final List<HomeSinger> singers;

  @override
  String toString() {
    return 'HomeResponse(name: $name, sliders: $sliders, songs: $songs, singers: $singers)';
  }

  @override
  bool operator ==(dynamic other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _HomeResponse &&
            const DeepCollectionEquality().equals(other.name, name) &&
            const DeepCollectionEquality().equals(other.sliders, sliders) &&
            const DeepCollectionEquality().equals(other.songs, songs) &&
            const DeepCollectionEquality().equals(other.singers, singers));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(name),
      const DeepCollectionEquality().hash(sliders),
      const DeepCollectionEquality().hash(songs),
      const DeepCollectionEquality().hash(singers));

  @JsonKey(ignore: true)
  @override
  _$HomeResponseCopyWith<_HomeResponse> get copyWith =>
      __$HomeResponseCopyWithImpl<_HomeResponse>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$_HomeResponseToJson(this);
  }
}

abstract class _HomeResponse implements HomeResponse {
  const factory _HomeResponse(
      {String name,
      List<String> sliders,
      required HomeSongs songs,
      List<HomeSinger> singers}) = _$_HomeResponse;

  factory _HomeResponse.fromJson(Map<String, dynamic> json) =
      _$_HomeResponse.fromJson;

  @override
  String get name;
  @override
  List<String> get sliders;
  @override
  HomeSongs get songs;
  @override
  List<HomeSinger> get singers;
  @override
  @JsonKey(ignore: true)
  _$HomeResponseCopyWith<_HomeResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

HomeSinger _$HomeSingerFromJson(Map<String, dynamic> json) {
  return _HomeSinger.fromJson(json);
}

/// @nodoc
class _$HomeSingerTearOff {
  const _$HomeSingerTearOff();

  _HomeSinger call(
      {int id = 0,
      String nameScript = '',
      String smallImageUrl = _defaultImgUrl,
      int songsCount = 0,
      int categoriesCount = 0}) {
    return _HomeSinger(
      id: id,
      nameScript: nameScript,
      smallImageUrl: smallImageUrl,
      songsCount: songsCount,
      categoriesCount: categoriesCount,
    );
  }

  HomeSinger fromJson(Map<String, Object?> json) {
    return HomeSinger.fromJson(json);
  }
}

/// @nodoc
const $HomeSinger = _$HomeSingerTearOff();

/// @nodoc
mixin _$HomeSinger {
  int get id => throw _privateConstructorUsedError;
  String get nameScript => throw _privateConstructorUsedError;
  String get smallImageUrl => throw _privateConstructorUsedError;
  int get songsCount => throw _privateConstructorUsedError;
  int get categoriesCount => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $HomeSingerCopyWith<HomeSinger> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HomeSingerCopyWith<$Res> {
  factory $HomeSingerCopyWith(
          HomeSinger value, $Res Function(HomeSinger) then) =
      _$HomeSingerCopyWithImpl<$Res>;
  $Res call(
      {int id,
      String nameScript,
      String smallImageUrl,
      int songsCount,
      int categoriesCount});
}

/// @nodoc
class _$HomeSingerCopyWithImpl<$Res> implements $HomeSingerCopyWith<$Res> {
  _$HomeSingerCopyWithImpl(this._value, this._then);

  final HomeSinger _value;
  // ignore: unused_field
  final $Res Function(HomeSinger) _then;

  @override
  $Res call({
    Object? id = freezed,
    Object? nameScript = freezed,
    Object? smallImageUrl = freezed,
    Object? songsCount = freezed,
    Object? categoriesCount = freezed,
  }) {
    return _then(_value.copyWith(
      id: id == freezed
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      nameScript: nameScript == freezed
          ? _value.nameScript
          : nameScript // ignore: cast_nullable_to_non_nullable
              as String,
      smallImageUrl: smallImageUrl == freezed
          ? _value.smallImageUrl
          : smallImageUrl // ignore: cast_nullable_to_non_nullable
              as String,
      songsCount: songsCount == freezed
          ? _value.songsCount
          : songsCount // ignore: cast_nullable_to_non_nullable
              as int,
      categoriesCount: categoriesCount == freezed
          ? _value.categoriesCount
          : categoriesCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
abstract class _$HomeSingerCopyWith<$Res> implements $HomeSingerCopyWith<$Res> {
  factory _$HomeSingerCopyWith(
          _HomeSinger value, $Res Function(_HomeSinger) then) =
      __$HomeSingerCopyWithImpl<$Res>;
  @override
  $Res call(
      {int id,
      String nameScript,
      String smallImageUrl,
      int songsCount,
      int categoriesCount});
}

/// @nodoc
class __$HomeSingerCopyWithImpl<$Res> extends _$HomeSingerCopyWithImpl<$Res>
    implements _$HomeSingerCopyWith<$Res> {
  __$HomeSingerCopyWithImpl(
      _HomeSinger _value, $Res Function(_HomeSinger) _then)
      : super(_value, (v) => _then(v as _HomeSinger));

  @override
  _HomeSinger get _value => super._value as _HomeSinger;

  @override
  $Res call({
    Object? id = freezed,
    Object? nameScript = freezed,
    Object? smallImageUrl = freezed,
    Object? songsCount = freezed,
    Object? categoriesCount = freezed,
  }) {
    return _then(_HomeSinger(
      id: id == freezed
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      nameScript: nameScript == freezed
          ? _value.nameScript
          : nameScript // ignore: cast_nullable_to_non_nullable
              as String,
      smallImageUrl: smallImageUrl == freezed
          ? _value.smallImageUrl
          : smallImageUrl // ignore: cast_nullable_to_non_nullable
              as String,
      songsCount: songsCount == freezed
          ? _value.songsCount
          : songsCount // ignore: cast_nullable_to_non_nullable
              as int,
      categoriesCount: categoriesCount == freezed
          ? _value.categoriesCount
          : categoriesCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _$_HomeSinger implements _HomeSinger {
  const _$_HomeSinger(
      {this.id = 0,
      this.nameScript = '',
      this.smallImageUrl = _defaultImgUrl,
      this.songsCount = 0,
      this.categoriesCount = 0});

  factory _$_HomeSinger.fromJson(Map<String, dynamic> json) =>
      _$$_HomeSingerFromJson(json);

  @JsonKey()
  @override
  final int id;
  @JsonKey()
  @override
  final String nameScript;
  @JsonKey()
  @override
  final String smallImageUrl;
  @JsonKey()
  @override
  final int songsCount;
  @JsonKey()
  @override
  final int categoriesCount;

  @override
  String toString() {
    return 'HomeSinger(id: $id, nameScript: $nameScript, smallImageUrl: $smallImageUrl, songsCount: $songsCount, categoriesCount: $categoriesCount)';
  }

  @override
  bool operator ==(dynamic other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _HomeSinger &&
            const DeepCollectionEquality().equals(other.id, id) &&
            const DeepCollectionEquality()
                .equals(other.nameScript, nameScript) &&
            const DeepCollectionEquality()
                .equals(other.smallImageUrl, smallImageUrl) &&
            const DeepCollectionEquality()
                .equals(other.songsCount, songsCount) &&
            const DeepCollectionEquality()
                .equals(other.categoriesCount, categoriesCount));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(id),
      const DeepCollectionEquality().hash(nameScript),
      const DeepCollectionEquality().hash(smallImageUrl),
      const DeepCollectionEquality().hash(songsCount),
      const DeepCollectionEquality().hash(categoriesCount));

  @JsonKey(ignore: true)
  @override
  _$HomeSingerCopyWith<_HomeSinger> get copyWith =>
      __$HomeSingerCopyWithImpl<_HomeSinger>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$_HomeSingerToJson(this);
  }
}

abstract class _HomeSinger implements HomeSinger {
  const factory _HomeSinger(
      {int id,
      String nameScript,
      String smallImageUrl,
      int songsCount,
      int categoriesCount}) = _$_HomeSinger;

  factory _HomeSinger.fromJson(Map<String, dynamic> json) =
      _$_HomeSinger.fromJson;

  @override
  int get id;
  @override
  String get nameScript;
  @override
  String get smallImageUrl;
  @override
  int get songsCount;
  @override
  int get categoriesCount;
  @override
  @JsonKey(ignore: true)
  _$HomeSingerCopyWith<_HomeSinger> get copyWith =>
      throw _privateConstructorUsedError;
}

HomeSongs _$HomeSongsFromJson(Map<String, dynamic> json) {
  return _HomeSongs.fromJson(json);
}

/// @nodoc
class _$HomeSongsTearOff {
  const _$HomeSongsTearOff();

  _HomeSongs call(
      {List<HomeSong> latest = const [], List<HomeSong> popular = const []}) {
    return _HomeSongs(
      latest: latest,
      popular: popular,
    );
  }

  HomeSongs fromJson(Map<String, Object?> json) {
    return HomeSongs.fromJson(json);
  }
}

/// @nodoc
const $HomeSongs = _$HomeSongsTearOff();

/// @nodoc
mixin _$HomeSongs {
  List<HomeSong> get latest => throw _privateConstructorUsedError;
  List<HomeSong> get popular => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $HomeSongsCopyWith<HomeSongs> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HomeSongsCopyWith<$Res> {
  factory $HomeSongsCopyWith(HomeSongs value, $Res Function(HomeSongs) then) =
      _$HomeSongsCopyWithImpl<$Res>;
  $Res call({List<HomeSong> latest, List<HomeSong> popular});
}

/// @nodoc
class _$HomeSongsCopyWithImpl<$Res> implements $HomeSongsCopyWith<$Res> {
  _$HomeSongsCopyWithImpl(this._value, this._then);

  final HomeSongs _value;
  // ignore: unused_field
  final $Res Function(HomeSongs) _then;

  @override
  $Res call({
    Object? latest = freezed,
    Object? popular = freezed,
  }) {
    return _then(_value.copyWith(
      latest: latest == freezed
          ? _value.latest
          : latest // ignore: cast_nullable_to_non_nullable
              as List<HomeSong>,
      popular: popular == freezed
          ? _value.popular
          : popular // ignore: cast_nullable_to_non_nullable
              as List<HomeSong>,
    ));
  }
}

/// @nodoc
abstract class _$HomeSongsCopyWith<$Res> implements $HomeSongsCopyWith<$Res> {
  factory _$HomeSongsCopyWith(
          _HomeSongs value, $Res Function(_HomeSongs) then) =
      __$HomeSongsCopyWithImpl<$Res>;
  @override
  $Res call({List<HomeSong> latest, List<HomeSong> popular});
}

/// @nodoc
class __$HomeSongsCopyWithImpl<$Res> extends _$HomeSongsCopyWithImpl<$Res>
    implements _$HomeSongsCopyWith<$Res> {
  __$HomeSongsCopyWithImpl(_HomeSongs _value, $Res Function(_HomeSongs) _then)
      : super(_value, (v) => _then(v as _HomeSongs));

  @override
  _HomeSongs get _value => super._value as _HomeSongs;

  @override
  $Res call({
    Object? latest = freezed,
    Object? popular = freezed,
  }) {
    return _then(_HomeSongs(
      latest: latest == freezed
          ? _value.latest
          : latest // ignore: cast_nullable_to_non_nullable
              as List<HomeSong>,
      popular: popular == freezed
          ? _value.popular
          : popular // ignore: cast_nullable_to_non_nullable
              as List<HomeSong>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$_HomeSongs implements _HomeSongs {
  const _$_HomeSongs({this.latest = const [], this.popular = const []});

  factory _$_HomeSongs.fromJson(Map<String, dynamic> json) =>
      _$$_HomeSongsFromJson(json);

  @JsonKey()
  @override
  final List<HomeSong> latest;
  @JsonKey()
  @override
  final List<HomeSong> popular;

  @override
  String toString() {
    return 'HomeSongs(latest: $latest, popular: $popular)';
  }

  @override
  bool operator ==(dynamic other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _HomeSongs &&
            const DeepCollectionEquality().equals(other.latest, latest) &&
            const DeepCollectionEquality().equals(other.popular, popular));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(latest),
      const DeepCollectionEquality().hash(popular));

  @JsonKey(ignore: true)
  @override
  _$HomeSongsCopyWith<_HomeSongs> get copyWith =>
      __$HomeSongsCopyWithImpl<_HomeSongs>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$_HomeSongsToJson(this);
  }
}

abstract class _HomeSongs implements HomeSongs {
  const factory _HomeSongs({List<HomeSong> latest, List<HomeSong> popular}) =
      _$_HomeSongs;

  factory _HomeSongs.fromJson(Map<String, dynamic> json) =
      _$_HomeSongs.fromJson;

  @override
  List<HomeSong> get latest;
  @override
  List<HomeSong> get popular;
  @override
  @JsonKey(ignore: true)
  _$HomeSongsCopyWith<_HomeSongs> get copyWith =>
      throw _privateConstructorUsedError;
}

HomeSong _$HomeSongFromJson(Map<String, dynamic> json) {
  return _HomeSong.fromJson(json);
}

/// @nodoc
class _$HomeSongTearOff {
  const _$HomeSongTearOff();

  _HomeSong call(
      {int id = 0,
      String nameScript = '',
      List<HomeSinger> singers = const [],
      int viewCount = 0}) {
    return _HomeSong(
      id: id,
      nameScript: nameScript,
      singers: singers,
      viewCount: viewCount,
    );
  }

  HomeSong fromJson(Map<String, Object?> json) {
    return HomeSong.fromJson(json);
  }
}

/// @nodoc
const $HomeSong = _$HomeSongTearOff();

/// @nodoc
mixin _$HomeSong {
  int get id => throw _privateConstructorUsedError;
  String get nameScript => throw _privateConstructorUsedError;
  List<HomeSinger> get singers => throw _privateConstructorUsedError;
  int get viewCount => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $HomeSongCopyWith<HomeSong> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $HomeSongCopyWith<$Res> {
  factory $HomeSongCopyWith(HomeSong value, $Res Function(HomeSong) then) =
      _$HomeSongCopyWithImpl<$Res>;
  $Res call(
      {int id, String nameScript, List<HomeSinger> singers, int viewCount});
}

/// @nodoc
class _$HomeSongCopyWithImpl<$Res> implements $HomeSongCopyWith<$Res> {
  _$HomeSongCopyWithImpl(this._value, this._then);

  final HomeSong _value;
  // ignore: unused_field
  final $Res Function(HomeSong) _then;

  @override
  $Res call({
    Object? id = freezed,
    Object? nameScript = freezed,
    Object? singers = freezed,
    Object? viewCount = freezed,
  }) {
    return _then(_value.copyWith(
      id: id == freezed
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      nameScript: nameScript == freezed
          ? _value.nameScript
          : nameScript // ignore: cast_nullable_to_non_nullable
              as String,
      singers: singers == freezed
          ? _value.singers
          : singers // ignore: cast_nullable_to_non_nullable
              as List<HomeSinger>,
      viewCount: viewCount == freezed
          ? _value.viewCount
          : viewCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
abstract class _$HomeSongCopyWith<$Res> implements $HomeSongCopyWith<$Res> {
  factory _$HomeSongCopyWith(_HomeSong value, $Res Function(_HomeSong) then) =
      __$HomeSongCopyWithImpl<$Res>;
  @override
  $Res call(
      {int id, String nameScript, List<HomeSinger> singers, int viewCount});
}

/// @nodoc
class __$HomeSongCopyWithImpl<$Res> extends _$HomeSongCopyWithImpl<$Res>
    implements _$HomeSongCopyWith<$Res> {
  __$HomeSongCopyWithImpl(_HomeSong _value, $Res Function(_HomeSong) _then)
      : super(_value, (v) => _then(v as _HomeSong));

  @override
  _HomeSong get _value => super._value as _HomeSong;

  @override
  $Res call({
    Object? id = freezed,
    Object? nameScript = freezed,
    Object? singers = freezed,
    Object? viewCount = freezed,
  }) {
    return _then(_HomeSong(
      id: id == freezed
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      nameScript: nameScript == freezed
          ? _value.nameScript
          : nameScript // ignore: cast_nullable_to_non_nullable
              as String,
      singers: singers == freezed
          ? _value.singers
          : singers // ignore: cast_nullable_to_non_nullable
              as List<HomeSinger>,
      viewCount: viewCount == freezed
          ? _value.viewCount
          : viewCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _$_HomeSong implements _HomeSong {
  const _$_HomeSong(
      {this.id = 0,
      this.nameScript = '',
      this.singers = const [],
      this.viewCount = 0});

  factory _$_HomeSong.fromJson(Map<String, dynamic> json) =>
      _$$_HomeSongFromJson(json);

  @JsonKey()
  @override
  final int id;
  @JsonKey()
  @override
  final String nameScript;
  @JsonKey()
  @override
  final List<HomeSinger> singers;
  @JsonKey()
  @override
  final int viewCount;

  @override
  String toString() {
    return 'HomeSong(id: $id, nameScript: $nameScript, singers: $singers, viewCount: $viewCount)';
  }

  @override
  bool operator ==(dynamic other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _HomeSong &&
            const DeepCollectionEquality().equals(other.id, id) &&
            const DeepCollectionEquality()
                .equals(other.nameScript, nameScript) &&
            const DeepCollectionEquality().equals(other.singers, singers) &&
            const DeepCollectionEquality().equals(other.viewCount, viewCount));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(id),
      const DeepCollectionEquality().hash(nameScript),
      const DeepCollectionEquality().hash(singers),
      const DeepCollectionEquality().hash(viewCount));

  @JsonKey(ignore: true)
  @override
  _$HomeSongCopyWith<_HomeSong> get copyWith =>
      __$HomeSongCopyWithImpl<_HomeSong>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$_HomeSongToJson(this);
  }
}

abstract class _HomeSong implements HomeSong {
  const factory _HomeSong(
      {int id,
      String nameScript,
      List<HomeSinger> singers,
      int viewCount}) = _$_HomeSong;

  factory _HomeSong.fromJson(Map<String, dynamic> json) = _$_HomeSong.fromJson;

  @override
  int get id;
  @override
  String get nameScript;
  @override
  List<HomeSinger> get singers;
  @override
  int get viewCount;
  @override
  @JsonKey(ignore: true)
  _$HomeSongCopyWith<_HomeSong> get copyWith =>
      throw _privateConstructorUsedError;
}
