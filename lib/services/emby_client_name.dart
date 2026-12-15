/// Emby 客户端身份名（`X-Emby-Authorization` 请求头里的 `Client=` 值）。
///
/// 部分 Emby 中转/反代会按 Client 名白名单拦截：不在名单内的客户端在登录
/// 接口就被 403（表现为「没有权限登录」），请求到不了 Emby 本体；此时改
/// UA 无效——被校验的是这个 Client 名。默认如实自报 HIMI，服务器表单可
/// 逐服务器覆盖（填中转放行的名字，如 Hills / Emby for Android）。
const String kEmbyClientName = 'HIMI';

/// 解析生效 Client 名：服务器自定义优先，空则回默认 [kEmbyClientName]。
String resolveEmbyClientName(String? custom) {
  final trimmed = custom?.trim() ?? '';
  return trimmed.isEmpty ? kEmbyClientName : trimmed;
}
