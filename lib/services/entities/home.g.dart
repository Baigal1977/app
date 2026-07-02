// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

HomeResponse _$HomeResponseFromJson(Map<String, dynamic> json) => HomeResponse(
      name: json['name'] as String? ?? 'GerKaraoke',
      sliders: (json['sliders'] as List<dynamic>?)
              ?.map((e) => HomeSlider.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      menus: json['menus'] == null
          ? _defaultHomeMenu
          : HomeMenu.fromJson(json['menus'] as Map<String, dynamic>),
      songs: json['songs'] == null
          ? const HomeSongs()
          : HomeSongs.fromJson(json['songs'] as Map<String, dynamic>),
      singers: (json['singers'] as List<dynamic>?)
              ?.map((e) => HomeSinger.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      payment: json['payment'] == null
          ? const HomePayment()
          : HomePayment.fromJson(json['payment'] as Map<String, dynamic>),
      login: json['login'] == null
          ? const HomeLogin()
          : HomeLogin.fromJson(json['login'] as Map<String, dynamic>),
      colors: json['colors'] == null
          ? const HomeColors()
          : HomeColors.fromJson(json['colors'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$HomeResponseToJson(HomeResponse instance) =>
    <String, dynamic>{
      'name': instance.name,
      'sliders': instance.sliders,
      'menus': instance.menus,
      'songs': instance.songs,
      'singers': instance.singers,
      'payment': instance.payment,
      'login': instance.login,
      'colors': instance.colors,
    };

HomeColors _$HomeColorsFromJson(Map<String, dynamic> json) => HomeColors(
      bg: json['bg'] as String? ?? '#303030',
      nav: json['nav'] as String? ?? '#303030',
      text: json['text'] as String? ?? '#ffffff',
    );

Map<String, dynamic> _$HomeColorsToJson(HomeColors instance) =>
    <String, dynamic>{
      'bg': instance.bg,
      'nav': instance.nav,
      'text': instance.text,
    };

HomePayment _$HomePaymentFromJson(Map<String, dynamic> json) => HomePayment(
      image: json['image'] as String? ?? '',
      enabled: json['enabled'] as bool? ?? false,
    );

Map<String, dynamic> _$HomePaymentToJson(HomePayment instance) =>
    <String, dynamic>{
      'image': instance.image,
      'enabled': instance.enabled,
    };

HomeLogin _$HomeLoginFromJson(Map<String, dynamic> json) => HomeLogin(
      enabled: json['enabled'] as bool? ?? false,
    );

Map<String, dynamic> _$HomeLoginToJson(HomeLogin instance) => <String, dynamic>{
      'enabled': instance.enabled,
    };

HomeMenuItem _$HomeMenuItemFromJson(Map<String, dynamic> json) => HomeMenuItem(
      hash: json['hash'] as String? ?? _defaultBlurHash,
      image: json['image'] as String? ?? _defaultImgUrl,
      imageNew: json['image_new'] as String? ?? _defaultImgUrl,
    );

Map<String, dynamic> _$HomeMenuItemToJson(HomeMenuItem instance) =>
    <String, dynamic>{
      'hash': instance.hash,
      'image': instance.image,
      'image_new': instance.imageNew,
    };

HomeMenu _$HomeMenuFromJson(Map<String, dynamic> json) => HomeMenu(
      saved: json['saved'] == null
          ? _defaultHomeMenuItem
          : HomeMenuItem.fromJson(json['saved'] as Map<String, dynamic>),
      songs: json['songs'] == null
          ? _defaultHomeMenuItem
          : HomeMenuItem.fromJson(json['songs'] as Map<String, dynamic>),
      types: json['types'] == null
          ? _defaultHomeMenuItem
          : HomeMenuItem.fromJson(json['types'] as Map<String, dynamic>),
      singers: json['singers'] == null
          ? _defaultHomeMenuItem
          : HomeMenuItem.fromJson(json['singers'] as Map<String, dynamic>),
      products: json['products'] == null
          ? _defaultHomeMenuItem
          : HomeMenuItem.fromJson(json['products'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$HomeMenuToJson(HomeMenu instance) => <String, dynamic>{
      'saved': instance.saved,
      'songs': instance.songs,
      'types': instance.types,
      'singers': instance.singers,
      'products': instance.products,
    };

HomeSlider _$HomeSliderFromJson(Map<String, dynamic> json) => HomeSlider(
      hash: json['hash'] as String? ?? _defaultBlurHash,
      url: json['url'] as String? ?? _defaultImgUrl,
    );

Map<String, dynamic> _$HomeSliderToJson(HomeSlider instance) =>
    <String, dynamic>{
      'hash': instance.hash,
      'url': instance.url,
    };

HomeSinger _$HomeSingerFromJson(Map<String, dynamic> json) => HomeSinger(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      nameScript: json['name_script'] as String? ?? '',
      smallImageUrl: json['small_img_url'] as String? ?? _defaultImgUrl,
      smallImageBlurHash:
          json['small_img_blur_hash'] as String? ?? _defaultBlurHash,
      bigImageUrl: json['big_img_url'] as String? ?? _defaultImgUrl,
      bigImageBlurHash:
          json['big_img_blur_hash'] as String? ?? _defaultBlurHash,
      songsCount: json['songs_count'] as int? ?? 0,
    );

Map<String, dynamic> _$HomeSingerToJson(HomeSinger instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name_script': instance.nameScript,
      'name': instance.name,
      'small_img_url': instance.smallImageUrl,
      'small_img_blur_hash': instance.smallImageBlurHash,
      'big_img_url': instance.bigImageUrl,
      'big_img_blur_hash': instance.bigImageBlurHash,
      'songs_count': instance.songsCount,
    };

HomeSongs _$HomeSongsFromJson(Map<String, dynamic> json) => HomeSongs(
      latest: (json['latest'] as List<dynamic>?)
              ?.map((e) => HomeSong.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      popular: (json['popular'] as List<dynamic>?)
              ?.map((e) => HomeSong.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      suggested: (json['suggested'] as List<dynamic>?)
              ?.map((e) => HomeSong.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      monthly: (json['monthly'] as List<dynamic>?)
              ?.map((e) => HomeMonthGroup.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$HomeSongsToJson(HomeSongs instance) => <String, dynamic>{
      'latest': instance.latest,
      'popular': instance.popular,
      'suggested': instance.suggested,
      'monthly': instance.monthly,
    };

HomeMonthGroup _$HomeMonthGroupFromJson(Map<String, dynamic> json) =>
    HomeMonthGroup(
      month: json['month'] as String? ?? '',
      label: json['label'] as String? ?? '',
      songs: (json['songs'] as List<dynamic>?)
              ?.map((e) => HomeSong.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$HomeMonthGroupToJson(HomeMonthGroup instance) =>
    <String, dynamic>{
      'month': instance.month,
      'label': instance.label,
      'songs': instance.songs,
    };

HomeSong _$HomeSongFromJson(Map<String, dynamic> json) => HomeSong(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      nameScript: json['name_script'] as String? ?? '',
      singers: (json['singers'] as List<dynamic>?)
              ?.map((e) => HomeSinger.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      viewCount: json['view_count'] as int? ?? 0,
      playCount: json['play_count'] as int? ?? 0,
    );

Map<String, dynamic> _$HomeSongToJson(HomeSong instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'name_script': instance.nameScript,
      'singers': instance.singers,
      'view_count': instance.viewCount,
      'play_count': instance.playCount,
    };
