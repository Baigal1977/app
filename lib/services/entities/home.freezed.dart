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
      required Songs songs,
      List<Singer> singers = const []}) {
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
  Songs get songs => throw _privateConstructorUsedError;
  List<Singer> get singers => throw _privateConstructorUsedError;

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
      {String name, List<String> sliders, Songs songs, List<Singer> singers});

  $SongsCopyWith<$Res> get songs;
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
              as Songs,
      singers: singers == freezed
          ? _value.singers
          : singers // ignore: cast_nullable_to_non_nullable
              as List<Singer>,
    ));
  }

  @override
  $SongsCopyWith<$Res> get songs {
    return $SongsCopyWith<$Res>(_value.songs, (value) {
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
      {String name, List<String> sliders, Songs songs, List<Singer> singers});

  @override
  $SongsCopyWith<$Res> get songs;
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
              as Songs,
      singers: singers == freezed
          ? _value.singers
          : singers // ignore: cast_nullable_to_non_nullable
              as List<Singer>,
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
  final Songs songs;
  @JsonKey()
  @override
  final List<Singer> singers;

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
      required Songs songs,
      List<Singer> singers}) = _$_HomeResponse;

  factory _HomeResponse.fromJson(Map<String, dynamic> json) =
      _$_HomeResponse.fromJson;

  @override
  String get name;
  @override
  List<String> get sliders;
  @override
  Songs get songs;
  @override
  List<Singer> get singers;
  @override
  @JsonKey(ignore: true)
  _$HomeResponseCopyWith<_HomeResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

Singer _$SingerFromJson(Map<String, dynamic> json) {
  return _Singer.fromJson(json);
}

/// @nodoc
class _$SingerTearOff {
  const _$SingerTearOff();

  _Singer call(
      {int id = 0,
      String nameScript = '',
      String smallImageUrl = _defaultImgUrl,
      int songsCount = 0,
      int categoriesCount = 0}) {
    return _Singer(
      id: id,
      nameScript: nameScript,
      smallImageUrl: smallImageUrl,
      songsCount: songsCount,
      categoriesCount: categoriesCount,
    );
  }

  Singer fromJson(Map<String, Object?> json) {
    return Singer.fromJson(json);
  }
}

/// @nodoc
const $Singer = _$SingerTearOff();

/// @nodoc
mixin _$Singer {
  int get id => throw _privateConstructorUsedError;
  String get nameScript => throw _privateConstructorUsedError;
  String get smallImageUrl => throw _privateConstructorUsedError;
  int get songsCount => throw _privateConstructorUsedError;
  int get categoriesCount => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $SingerCopyWith<Singer> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SingerCopyWith<$Res> {
  factory $SingerCopyWith(Singer value, $Res Function(Singer) then) =
      _$SingerCopyWithImpl<$Res>;
  $Res call(
      {int id,
      String nameScript,
      String smallImageUrl,
      int songsCount,
      int categoriesCount});
}

/// @nodoc
class _$SingerCopyWithImpl<$Res> implements $SingerCopyWith<$Res> {
  _$SingerCopyWithImpl(this._value, this._then);

  final Singer _value;
  // ignore: unused_field
  final $Res Function(Singer) _then;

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
abstract class _$SingerCopyWith<$Res> implements $SingerCopyWith<$Res> {
  factory _$SingerCopyWith(_Singer value, $Res Function(_Singer) then) =
      __$SingerCopyWithImpl<$Res>;
  @override
  $Res call(
      {int id,
      String nameScript,
      String smallImageUrl,
      int songsCount,
      int categoriesCount});
}

/// @nodoc
class __$SingerCopyWithImpl<$Res> extends _$SingerCopyWithImpl<$Res>
    implements _$SingerCopyWith<$Res> {
  __$SingerCopyWithImpl(_Singer _value, $Res Function(_Singer) _then)
      : super(_value, (v) => _then(v as _Singer));

  @override
  _Singer get _value => super._value as _Singer;

  @override
  $Res call({
    Object? id = freezed,
    Object? nameScript = freezed,
    Object? smallImageUrl = freezed,
    Object? songsCount = freezed,
    Object? categoriesCount = freezed,
  }) {
    return _then(_Singer(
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
class _$_Singer implements _Singer {
  const _$_Singer(
      {this.id = 0,
      this.nameScript = '',
      this.smallImageUrl = _defaultImgUrl,
      this.songsCount = 0,
      this.categoriesCount = 0});

  factory _$_Singer.fromJson(Map<String, dynamic> json) =>
      _$$_SingerFromJson(json);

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
    return 'Singer(id: $id, nameScript: $nameScript, smallImageUrl: $smallImageUrl, songsCount: $songsCount, categoriesCount: $categoriesCount)';
  }

  @override
  bool operator ==(dynamic other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Singer &&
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
  _$SingerCopyWith<_Singer> get copyWith =>
      __$SingerCopyWithImpl<_Singer>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$_SingerToJson(this);
  }
}

abstract class _Singer implements Singer {
  const factory _Singer(
      {int id,
      String nameScript,
      String smallImageUrl,
      int songsCount,
      int categoriesCount}) = _$_Singer;

  factory _Singer.fromJson(Map<String, dynamic> json) = _$_Singer.fromJson;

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
  _$SingerCopyWith<_Singer> get copyWith => throw _privateConstructorUsedError;
}

Songs _$SongsFromJson(Map<String, dynamic> json) {
  return _Songs.fromJson(json);
}

/// @nodoc
class _$SongsTearOff {
  const _$SongsTearOff();

  _Songs call({List<Song> latest = const [], List<Song> popular = const []}) {
    return _Songs(
      latest: latest,
      popular: popular,
    );
  }

  Songs fromJson(Map<String, Object?> json) {
    return Songs.fromJson(json);
  }
}

/// @nodoc
const $Songs = _$SongsTearOff();

/// @nodoc
mixin _$Songs {
  List<Song> get latest => throw _privateConstructorUsedError;
  List<Song> get popular => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $SongsCopyWith<Songs> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SongsCopyWith<$Res> {
  factory $SongsCopyWith(Songs value, $Res Function(Songs) then) =
      _$SongsCopyWithImpl<$Res>;
  $Res call({List<Song> latest, List<Song> popular});
}

/// @nodoc
class _$SongsCopyWithImpl<$Res> implements $SongsCopyWith<$Res> {
  _$SongsCopyWithImpl(this._value, this._then);

  final Songs _value;
  // ignore: unused_field
  final $Res Function(Songs) _then;

  @override
  $Res call({
    Object? latest = freezed,
    Object? popular = freezed,
  }) {
    return _then(_value.copyWith(
      latest: latest == freezed
          ? _value.latest
          : latest // ignore: cast_nullable_to_non_nullable
              as List<Song>,
      popular: popular == freezed
          ? _value.popular
          : popular // ignore: cast_nullable_to_non_nullable
              as List<Song>,
    ));
  }
}

/// @nodoc
abstract class _$SongsCopyWith<$Res> implements $SongsCopyWith<$Res> {
  factory _$SongsCopyWith(_Songs value, $Res Function(_Songs) then) =
      __$SongsCopyWithImpl<$Res>;
  @override
  $Res call({List<Song> latest, List<Song> popular});
}

/// @nodoc
class __$SongsCopyWithImpl<$Res> extends _$SongsCopyWithImpl<$Res>
    implements _$SongsCopyWith<$Res> {
  __$SongsCopyWithImpl(_Songs _value, $Res Function(_Songs) _then)
      : super(_value, (v) => _then(v as _Songs));

  @override
  _Songs get _value => super._value as _Songs;

  @override
  $Res call({
    Object? latest = freezed,
    Object? popular = freezed,
  }) {
    return _then(_Songs(
      latest: latest == freezed
          ? _value.latest
          : latest // ignore: cast_nullable_to_non_nullable
              as List<Song>,
      popular: popular == freezed
          ? _value.popular
          : popular // ignore: cast_nullable_to_non_nullable
              as List<Song>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$_Songs implements _Songs {
  const _$_Songs({this.latest = const [], this.popular = const []});

  factory _$_Songs.fromJson(Map<String, dynamic> json) =>
      _$$_SongsFromJson(json);

  @JsonKey()
  @override
  final List<Song> latest;
  @JsonKey()
  @override
  final List<Song> popular;

  @override
  String toString() {
    return 'Songs(latest: $latest, popular: $popular)';
  }

  @override
  bool operator ==(dynamic other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Songs &&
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
  _$SongsCopyWith<_Songs> get copyWith =>
      __$SongsCopyWithImpl<_Songs>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$_SongsToJson(this);
  }
}

abstract class _Songs implements Songs {
  const factory _Songs({List<Song> latest, List<Song> popular}) = _$_Songs;

  factory _Songs.fromJson(Map<String, dynamic> json) = _$_Songs.fromJson;

  @override
  List<Song> get latest;
  @override
  List<Song> get popular;
  @override
  @JsonKey(ignore: true)
  _$SongsCopyWith<_Songs> get copyWith => throw _privateConstructorUsedError;
}

Song _$SongFromJson(Map<String, dynamic> json) {
  return _Song.fromJson(json);
}

/// @nodoc
class _$SongTearOff {
  const _$SongTearOff();

  _Song call(
      {int id = 0,
      String nameScript = '',
      List<Singer> singers = const [],
      int viewCount = 0}) {
    return _Song(
      id: id,
      nameScript: nameScript,
      singers: singers,
      viewCount: viewCount,
    );
  }

  Song fromJson(Map<String, Object?> json) {
    return Song.fromJson(json);
  }
}

/// @nodoc
const $Song = _$SongTearOff();

/// @nodoc
mixin _$Song {
  int get id => throw _privateConstructorUsedError;
  String get nameScript => throw _privateConstructorUsedError;
  List<Singer> get singers => throw _privateConstructorUsedError;
  int get viewCount => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $SongCopyWith<Song> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SongCopyWith<$Res> {
  factory $SongCopyWith(Song value, $Res Function(Song) then) =
      _$SongCopyWithImpl<$Res>;
  $Res call({int id, String nameScript, List<Singer> singers, int viewCount});
}

/// @nodoc
class _$SongCopyWithImpl<$Res> implements $SongCopyWith<$Res> {
  _$SongCopyWithImpl(this._value, this._then);

  final Song _value;
  // ignore: unused_field
  final $Res Function(Song) _then;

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
              as List<Singer>,
      viewCount: viewCount == freezed
          ? _value.viewCount
          : viewCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
abstract class _$SongCopyWith<$Res> implements $SongCopyWith<$Res> {
  factory _$SongCopyWith(_Song value, $Res Function(_Song) then) =
      __$SongCopyWithImpl<$Res>;
  @override
  $Res call({int id, String nameScript, List<Singer> singers, int viewCount});
}

/// @nodoc
class __$SongCopyWithImpl<$Res> extends _$SongCopyWithImpl<$Res>
    implements _$SongCopyWith<$Res> {
  __$SongCopyWithImpl(_Song _value, $Res Function(_Song) _then)
      : super(_value, (v) => _then(v as _Song));

  @override
  _Song get _value => super._value as _Song;

  @override
  $Res call({
    Object? id = freezed,
    Object? nameScript = freezed,
    Object? singers = freezed,
    Object? viewCount = freezed,
  }) {
    return _then(_Song(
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
              as List<Singer>,
      viewCount: viewCount == freezed
          ? _value.viewCount
          : viewCount // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

@JsonSerializable(fieldRename: FieldRename.snake)
class _$_Song implements _Song {
  const _$_Song(
      {this.id = 0,
      this.nameScript = '',
      this.singers = const [],
      this.viewCount = 0});

  factory _$_Song.fromJson(Map<String, dynamic> json) => _$$_SongFromJson(json);

  @JsonKey()
  @override
  final int id;
  @JsonKey()
  @override
  final String nameScript;
  @JsonKey()
  @override
  final List<Singer> singers;
  @JsonKey()
  @override
  final int viewCount;

  @override
  String toString() {
    return 'Song(id: $id, nameScript: $nameScript, singers: $singers, viewCount: $viewCount)';
  }

  @override
  bool operator ==(dynamic other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Song &&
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
  _$SongCopyWith<_Song> get copyWith =>
      __$SongCopyWithImpl<_Song>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$_SongToJson(this);
  }
}

abstract class _Song implements Song {
  const factory _Song(
      {int id,
      String nameScript,
      List<Singer> singers,
      int viewCount}) = _$_Song;

  factory _Song.fromJson(Map<String, dynamic> json) = _$_Song.fromJson;

  @override
  int get id;
  @override
  String get nameScript;
  @override
  List<Singer> get singers;
  @override
  int get viewCount;
  @override
  @JsonKey(ignore: true)
  _$SongCopyWith<_Song> get copyWith => throw _privateConstructorUsedError;
}
