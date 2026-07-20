import 'dart:convert';

import 'package:crypto/crypto.dart' as crypto;

/// 支持哈希算法的枚举。
enum FlCryptoAlgorithm { md5, sha1, sha256, sha512 }

/// 加密工具类。
///
/// 基于 [crypto] 包提供哈希、HMAC、Base64 等常用加密操作。
///
/// ```dart
/// final md5  = CryptoUtils.md5('hello');            // "5d41402abc4b2a76b9719d911017c592"
/// final sha256 = CryptoUtils.sha256('hello');       // "2cf24dba5fb0a30e26e83b2ac5b9e29e..."
/// final hmac = CryptoUtils.hmac('key', 'message');  // HMAC-SHA256
/// final b64  = CryptoUtils.base64Encode('hello');   // "aGVsbG8="
/// ```
class FlCryptoUtils {
  FlCryptoUtils._();

  // ────────────────────────────────────────────
  //  哈希
  // ────────────────────────────────────────────

  /// MD5 哈希，返回 32 位小写十六进制字符串。
  ///
  /// [input] 为空时返回空字符串。
  static String md5(String? input) {
    if (input == null || input.isEmpty) return '';
    return _toHex(convertHash(input, FlCryptoAlgorithm.md5));
  }

  /// SHA-1 哈希，返回 40 位小写十六进制字符串。
  static String sha1(String? input) {
    if (input == null || input.isEmpty) return '';
    return _toHex(convertHash(input, FlCryptoAlgorithm.sha1));
  }

  /// SHA-256 哈希，返回 64 位小写十六进制字符串。
  static String sha256(String? input) {
    if (input == null || input.isEmpty) return '';
    return _toHex(convertHash(input, FlCryptoAlgorithm.sha256));
  }

  /// SHA-512 哈希，返回 128 位小写十六进制字符串。
  static String sha512(String? input) {
    if (input == null || input.isEmpty) return '';
    return _toHex(convertHash(input, FlCryptoAlgorithm.sha512));
  }

  /// 使用指定 [algorithm] 对 [input] 进行哈希，返回 [Digest]。
  ///
  /// [input] 为空时返回空 Digest。
  static crypto.Digest convertHash(String? input, FlCryptoAlgorithm algorithm) {
    if (input == null || input.isEmpty) return crypto.Digest([]);
    final bytes = utf8.encode(input);
    return _hash(bytes, algorithm);
  }

  /// 对字节数组 [bytes] 执行指定 [algorithm] 哈希。
  static crypto.Digest _hash(List<int> bytes, FlCryptoAlgorithm algorithm) {
    return _getHashInstance(algorithm).convert(bytes);
  }

  // ────────────────────────────────────────────
  //  HMAC
  // ────────────────────────────────────────────

  /// HMAC 签名，默认使用 SHA-256。
  ///
  /// [key] 和 [message] 均为字符串，返回十六进制字符串。
  ///
  /// ```dart
  /// CryptoUtils.hmac('secret', 'hello');               // HMAC-SHA256
  /// FlCryptoUtils.hmac('secret', 'hello', algorithm: FlCryptoAlgorithm.sha1);
  /// ```
  static String hmac(
    String? key,
    String? message, {
    FlCryptoAlgorithm algorithm = FlCryptoAlgorithm.sha256,
  }) {
    if (key == null || key.isEmpty || message == null || message.isEmpty) {
      return '';
    }
    final keyBytes = utf8.encode(key);
    final msgBytes = utf8.encode(message);
    final hashInstance = _getHashInstance(algorithm);
    final hmacObj = crypto.Hmac(hashInstance, keyBytes);
    final digest = hmacObj.convert(msgBytes);
    return _toHex(digest);
  }

  /// 根据 [algorithm] 返回对应的顶级 [Hash] 实例。
  static crypto.Hash _getHashInstance(FlCryptoAlgorithm algorithm) {
    return switch (algorithm) {
      FlCryptoAlgorithm.md5 => crypto.md5,
      FlCryptoAlgorithm.sha1 => crypto.sha1,
      FlCryptoAlgorithm.sha256 => crypto.sha256,
      FlCryptoAlgorithm.sha512 => crypto.sha512,
    };
  }

  /// 将 [Digest] 转为小写十六进制字符串。
  static String _toHex(crypto.Digest digest) {
    return digest.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  // ────────────────────────────────────────────
  //  字节 / 十六进制转换
  // ────────────────────────────────────────────

  /// 将十六进制字符串解码为字节列表。
  ///
  /// 输入如 `"5d41402abc"`，返回对应的字节数组。
  /// 输入为空或包含非法字符时返回空列表。
  static List<int> hexDecode(String? hex) {
    if (hex == null || hex.isEmpty) return [];
    try {
      final cleaned = hex.replaceAll(' ', '');
      if (cleaned.length.isOdd) return [];
      return List.generate(
        cleaned.length ~/ 2,
        (i) => int.parse(cleaned.substring(i * 2, i * 2 + 2), radix: 16),
      );
    } catch (_) {
      return [];
    }
  }

  /// 将字节列表转为小写十六进制字符串。
  static String hexEncode(List<int>? bytes) {
    if (bytes == null || bytes.isEmpty) return '';
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  // ────────────────────────────────────────────
  //  Base64
  // ────────────────────────────────────────────

  /// Base64 编码。[input] 为空时返回空字符串。
  static String base64Encode(String? input) {
    if (input == null || input.isEmpty) return '';
    return base64.encode(utf8.encode(input));
  }

  /// Base64 解码，返回原始字符串。
  ///
  /// 解码失败或输入为空时返回空字符串。
  static String base64Decode(String? input) {
    if (input == null || input.isEmpty) return '';
    try {
      return utf8.decode(base64.decode(input));
    } catch (_) {
      return '';
    }
  }

  /// Base64 URL 安全编码（替换 `+/` 为 `-_`，去掉末尾 `=`）。
  static String base64UrlEncode(String? input) {
    if (input == null || input.isEmpty) return '';
    return base64Url.encode(utf8.encode(input));
  }

  /// Base64 URL 安全解码。
  static String base64UrlDecode(String? input) {
    if (input == null || input.isEmpty) return '';
    try {
      return utf8.decode(base64Url.decode(input));
    } catch (_) {
      return '';
    }
  }

  /// 对字节数组执行 Base64 编码。
  static String base64EncodeBytes(List<int>? bytes) {
    if (bytes == null || bytes.isEmpty) return '';
    return base64.encode(bytes);
  }

  /// Base64 解码为字节数组。
  static List<int> base64DecodeBytes(String? input) {
    if (input == null || input.isEmpty) return [];
    try {
      return base64.decode(input);
    } catch (_) {
      return [];
    }
  }

  // ────────────────────────────────────────────
  //  摘要比较（防时序攻击）
  // ────────────────────────────────────────────

  /// 常量时间比较两个十六进制摘要字符串，防止时序攻击。
  ///
  /// 两个字符串长度不一致时直接返回 `false`。
  static bool secureCompare(String? a, String? b) {
    if (a == null || b == null) return false;
    if (a.length != b.length) return false;
    var result = 0;
    for (var i = 0; i < a.length; i++) {
      result |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return result == 0;
  }
}
