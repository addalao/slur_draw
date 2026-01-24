import 'dart:convert';
import 'dart:typed_data';

class TcpMessageReceiver {
  final List<int> _buffer = [];
  int? _expectedLength;

  String? onData(Uint8List data) {
    _buffer.addAll(data);

    while (true) {
      if (_expectedLength == null) {
        // 判断是否收到足够的长度字段数据(2字节)
        if (_buffer.length >= 2) {
          // 读取前2字节表示消息长度（大端）
          _expectedLength = (_buffer[0] << 8) + _buffer[1];
          _buffer.removeRange(0, 2);
        } else {
          // 长度数据还没收到完整，等待更多数据
          break;
        }
      }

      if (_expectedLength != null) {
        // 判断是否收到完整消息
        if (_buffer.length >= _expectedLength!) {
          // 提取完整消息
          List<int> messageBytes = _buffer.sublist(0, _expectedLength!);
          _buffer.removeRange(0, _expectedLength!);
          _buffer.clear();
          // 解码消息
          String message = utf8.decode(messageBytes);

          // 重置状态，准备接收下条消息
          _expectedLength = null;
          return message;
        } else {
          // 消息体未接收完整，等待更多数据
          break;
        }
      }
    }
    return null;
  }
}
