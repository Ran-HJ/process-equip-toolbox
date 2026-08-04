/// 浏览器文件下载服务（Web 条件导入入口）
///
/// - Web 平台：download_web.dart（Blob + <a download> 真下载）
/// - 其他平台/测试：download_stub.dart（静默空实现）
/// 用条件导入，保证 VM 测试环境也能编译（package:web 仅 Web 可用）。
library;

export 'download_stub.dart'
    if (dart.library.js_interop) 'download_web.dart';
