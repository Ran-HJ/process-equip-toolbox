/// Web 平台下载实现（package:web Blob + 临时 <a> 触发浏览器下载）
///
/// 原理：文本装进 Blob → URL.createObjectURL → <a download> 点击 → 下载。
/// 无需存储权限；文件名默认 `过控工具箱_计算记录_YYYYMMDD.txt`（PRD §3.5）。
library;

import 'dart:js_interop';

import 'package:web/web.dart' as web;

void downloadTextFile(String filename, String content) {
  final blob = web.Blob(
    [content.toJS].toJS,
    web.BlobPropertyBag(type: 'text/plain;charset=utf-8'),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = filename;
  web.document.body?.appendChild(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);
}

/// 导出文件名：过控工具箱_计算记录_YYYYMMDD.txt
String exportFileName() {
  final now = DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  return '过控工具箱_计算记录_${now.year}${two(now.month)}${two(now.day)}.txt';
}
