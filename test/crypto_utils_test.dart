import 'package:flutter_test/flutter_test.dart';

import 'package:fl_core_third/src/utils/fl_crypto_utils.dart';

void main() {
  group('MD5', () {
    test('hello 的 MD5', () {
      expect(FlCryptoUtils.md5('hello'), '5d41402abc4b2a76b9719d911017c592');
    });

    test('空字符串返回空', () {
      expect(FlCryptoUtils.md5(''), '');
      expect(FlCryptoUtils.md5(null), '');
    });
  });

  group('SHA-256', () {
    test('hello 的 SHA-256', () {
      expect(
        FlCryptoUtils.sha256('hello'),
        '2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824',
      );
    });
  });

  group('Base64', () {
    test('编码与解码', () {
      const input = 'hello world';
      final encoded = FlCryptoUtils.base64Encode(input);
      expect(encoded, 'aGVsbG8gd29ybGQ=');
      expect(FlCryptoUtils.base64Decode(encoded), input);
    });

    test('URL 安全编解码', () {
      const input = 'hello+world/=测试'; // 含 +/= 和中文字符
      final encoded = FlCryptoUtils.base64UrlEncode(input);
      expect(encoded.contains('+'), false);
      expect(encoded.contains('/'), false);
      expect(FlCryptoUtils.base64UrlDecode(encoded), input);
    });
  });

  group('HMAC', () {
    test('HMAC-SHA256 不为空', () {
      final result = FlCryptoUtils.hmac('key', 'message');
      expect(result.isNotEmpty, true);
      expect(result.length, 64); // SHA256 → 64 hex chars
    });

    test('空 key 或空 message 返回空', () {
      expect(FlCryptoUtils.hmac('', 'msg'), '');
      expect(FlCryptoUtils.hmac('key', ''), '');
      expect(FlCryptoUtils.hmac(null, 'msg'), '');
    });
  });

  group('secureCompare', () {
    test('相等返回 true', () {
      expect(FlCryptoUtils.secureCompare('abc', 'abc'), true);
    });

    test('不同长度返回 false', () {
      expect(FlCryptoUtils.secureCompare('abc', 'abcd'), false);
    });

    test('内容不同返回 false', () {
      expect(FlCryptoUtils.secureCompare('abc', 'abd'), false);
    });

    test('null 输入返回 false', () {
      expect(FlCryptoUtils.secureCompare(null, 'abc'), false);
    });
  });

  group('hexDecode / hexEncode', () {
    test('hexEncode 与 hexDecode 互逆', () {
      final bytes = [0x5d, 0x41, 0x40, 0x2a, 0xbc];
      final hex = FlCryptoUtils.hexEncode(bytes);
      expect(hex, '5d41402abc');
      expect(FlCryptoUtils.hexDecode(hex), bytes);
    });
  });
}
