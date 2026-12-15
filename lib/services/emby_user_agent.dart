/// 699：Emby 请求默认 User-Agent（API 与播放流统一）。
///
/// 【真机根因（cdn.fufuemby.top「别的客户端能添加，HIMI 不行」）】
/// 媒体中转/CDN 网关按 **UA 关键词白名单**拦截热链：实测含
/// `Dalvik` / `ExoPlayer` / `VLC` / `mpv` 的 UA 放行（200）；Dart 默认
/// UA（`Dart/3.x (dart:io)`）、ffmpeg 流默认（`Lavf/...`）、`okhttp` /
/// `Mozilla` / `Emby/x` / `HIMI/1.0` 一律 520/502 → Dart 侧 API 探测
/// 与 mpv 取流全部被挡。
///
/// 默认带 `mpv` 关键词：HIMI 的播放引擎就是 mpv，如实自报。各家中转
/// 白名单关键词不同，此为通用兜底；网关规则不认时只能服务器侧放行
///（或换线路）。
const String kEmbyUserAgent = 'HIMI/1.0 (mpv)';

/// 解析生效 UA：服务器自定义优先，空则回默认 [kEmbyUserAgent]。
///
/// 全项目所有 HTTP 出口（API / 图片 / 播放 / 原生封面）统一走本函数，
/// 保证「每服务器可自定义 UA」在各层一致生效。
String resolveEmbyUserAgent(String? custom) {
  final trimmed = custom?.trim() ?? '';
  return trimmed.isEmpty ? kEmbyUserAgent : trimmed;
}

/// 给请求头注入生效 UA（已带 User-Agent 时保留——每服务器自定义优先）。
///
/// 图片/缓存下载等散落出口统一走本函数，保证默认 UA 与自定义 UA 一致。
Map<String, String> withEmbyUa(Map<String, String>? headers, {String? userAgent}) {
  final h = <String, String>{...?headers};
  final existing = h['User-Agent']?.trim() ?? '';
  h['User-Agent'] =
      existing.isNotEmpty ? existing : resolveEmbyUserAgent(userAgent);
  return h;
}

/// 播放器取流 UA：与自定义 Client 名同步。
///
/// 中转网关对「登录用 Client 名」和「取流 UA」往往共用同一套白名单
/// （push.998club.xyz 实测：HIMI/mpv 403，Hills/Emby for Android 200）。
/// 因此填了自定义 Client 名就直接拿它当取流 UA，用户只需配一处；
/// 未填时退回自定义 UA，再退回默认 [kEmbyUserAgent]。
String resolvePlaybackUserAgent({String? clientName, String? userAgent}) {
  final client = clientName?.trim() ?? '';
  return client.isNotEmpty ? client : resolveEmbyUserAgent(userAgent);
}
