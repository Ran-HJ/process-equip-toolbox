/// 非 Web 平台（测试）用的下载空实现
library;

void downloadTextFile(String filename, String content) {
  // 非 Web 平台不下载（测试环境）
}

/// 导出文件名：过控工具箱_计算记录_YYYYMMDD.txt
String exportFileName() {
  final now = DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  return '过控工具箱_计算记录_${now.year}${two(now.month)}${two(now.day)}.txt';
}
