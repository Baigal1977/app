import 'package:json_annotation/json_annotation.dart';

part 'home.g.dart';

const _defaultImgUrl =
    'https://images.unsplash.com/photo-1646963834394-ecf3696d3de8?ixlib=rb-1.2.1&ixid=MnwxMjA3fDB8MHxwaG90by1wYWdlfHx8fGVufDB8fHx8&auto=format&fit=crop&w=800&q=80';

const _defaultBlurHash = 'LUL;srD%~qt7%iRj%Mof~WxuD%of';

const _defaultHomeMenuItem = HomeMenuItem();

const _defaultHomeMenu = HomeMenu();

@JsonSerializable()
class HomeResponse {
  String name;
  List<HomeSlider> sliders;
  HomeMenu menus;
  HomeSongs songs;
  List<HomeSinger> singers;
  HomePayment payment;
  HomeLogin login;
  HomeColors colors;

  HomeResponse({
    this.name = 'GerKaraoke',
    this.sliders = const [],
    this.menus = _defaultHomeMenu,
    this.songs = const HomeSongs(),
    this.singers = const [],
    this.payment = const HomePayment(),
    this.login = const HomeLogin(),
    this.colors = const HomeColors(),
  });

  factory HomeResponse.fromJson(Map<String, dynamic> json) => _$HomeResponseFromJson(json);

  Map<String, dynamic> toJson() => _$HomeResponseToJson(this);
}

@JsonSerializable()
class HomeColors {
  final String bg;
  final String nav;
  final String text;

  const HomeColors({
    this.bg = '#303030',
    this.nav = '#303030',
    this.text = '#ffffff',
  });

  factory HomeColors.fromJson(Map<String, dynamic> json) => _$HomeColorsFromJson(json);

  Map<String, dynamic> toJson() => _$HomeColorsToJson(this);
}

@JsonSerializable()
class HomePayment {
  final String image;
  final bool enabled;

  const HomePayment({
    this.image = '',
    this.enabled = false,
  });

  factory HomePayment.fromJson(Map<String, dynamic> json) => _$HomePaymentFromJson(json);

  Map<String, dynamic> toJson() => _$HomePaymentToJson(this);
}

@JsonSerializable()
class HomeLogin {
  final bool enabled;

  const HomeLogin({
    this.enabled = false,
  });

  factory HomeLogin.fromJson(Map<String, dynamic> json) => _$HomeLoginFromJson(json);

  Map<String, dynamic> toJson() => _$HomeLoginToJson(this);
}

@JsonSerializable()
class HomeMenuItem {
  final String hash;
  final String image;
  final String imageNew;

  const HomeMenuItem({
    this.hash = _defaultBlurHash,
    this.image = _defaultImgUrl,
    this.imageNew = _defaultImgUrl,
  });

  factory HomeMenuItem.fromJson(Map<String, dynamic> json) => _$HomeMenuItemFromJson(json);

  Map<String, dynamic> toJson() => _$HomeMenuItemToJson(this);
}

@JsonSerializable()
class HomeMenu {
  final HomeMenuItem saved;
  final HomeMenuItem songs;
  final HomeMenuItem types;
  final HomeMenuItem singers;
  final HomeMenuItem products;

  const HomeMenu({
    this.saved = _defaultHomeMenuItem,
    this.songs = _defaultHomeMenuItem,
    this.types = _defaultHomeMenuItem,
    this.singers = _defaultHomeMenuItem,
    this.products = _defaultHomeMenuItem,
  });

  factory HomeMenu.fromJson(Map<String, dynamic> json) => _$HomeMenuFromJson(json);

  Map<String, dynamic> toJson() => _$HomeMenuToJson(this);
}

@JsonSerializable()
class HomeSlider {
  final String hash;
  final String url;

  HomeSlider({
    this.hash = _defaultBlurHash,
    this.url = _defaultImgUrl,
  });

  factory HomeSlider.fromJson(Map<String, dynamic> json) => _$HomeSliderFromJson(json);

  Map<String, dynamic> toJson() => _$HomeSliderToJson(this);
}

@JsonSerializable()
class HomeSinger {
  final int id;
  final String nameScript;
  final String name;

  @JsonKey(name: 'small_img_url')
  final String smallImageUrl;

  @JsonKey(name: 'small_img_blur_hash')
  final String smallImageBlurHash;

  @JsonKey(name: 'big_img_url')
  final String bigImageUrl;

  @JsonKey(name: 'big_img_blur_hash')
  final String bigImageBlurHash;

  final int songsCount;

  HomeSinger({
    this.id = 0,
    this.name = '',
    this.nameScript = '',
    this.smallImageUrl = _defaultImgUrl,
    this.smallImageBlurHash = _defaultBlurHash,
    this.bigImageUrl = _defaultImgUrl,
    this.bigImageBlurHash = _defaultBlurHash,
    this.songsCount = 0,
  });

  factory HomeSinger.fromJson(Map<String, dynamic> json) => _$HomeSingerFromJson(json);

  Map<String, dynamic> toJson() => _$HomeSingerToJson(this);
}

@JsonSerializable()
class HomeSongs {
  final List<HomeSong> latest;
  final List<HomeSong> popular;
  final List<HomeSong> suggested;
  final List<HomeMonthGroup> monthly;

  const HomeSongs({
    this.latest = const [],
    this.popular = const [],
    this.suggested = const [],
    this.monthly = const [],
  });

  factory HomeSongs.fromJson(Map<String, dynamic> json) => _$HomeSongsFromJson(json);

  Map<String, dynamic> toJson() => _$HomeSongsToJson(this);
}

/// A "newly added" month bucket: `label` is a display string (e.g. "2026 оны
/// 3-р сар"), `songs` the songs added that month.
@JsonSerializable()
class HomeMonthGroup {
  final String month;
  final String label;
  final List<HomeSong> songs;

  const HomeMonthGroup({
    this.month = '',
    this.label = '',
    this.songs = const [],
  });

  factory HomeMonthGroup.fromJson(Map<String, dynamic> json) => _$HomeMonthGroupFromJson(json);

  Map<String, dynamic> toJson() => _$HomeMonthGroupToJson(this);
}

@JsonSerializable()
class HomeSong {
  final int id;
  final String name;
  final String nameScript;
  final List<HomeSinger> singers;
  final int viewCount;
  final int playCount;

  HomeSong({
    this.id = 0,
    this.name = '',
    this.nameScript = '',
    this.singers = const [],
    this.viewCount = 0,
    this.playCount = 0,
  });

  factory HomeSong.fromJson(Map<String, dynamic> json) => _$HomeSongFromJson(json);

  Map<String, dynamic> toJson() => _$HomeSongToJson(this);
}
