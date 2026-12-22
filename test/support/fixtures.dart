/// 测试夹具（base64 内嵌）：避免依赖磁盘文件，规避企业透明加密驱动对测试进程的影响。
library;

import 'dart:convert';
import 'dart:typed_data';

const Map<String, String> _fixtures = {
  'standard_utf8.csv':
    '5Lqk5piT5pe26Ze0LOS6pOaYk+exu+WeiyzmlLbmlK/mlrnlkJEs6YeR6aKdLOi0puaIt+WPtyzo'
    'tKbmiLflkI3np7As5a+55pa55oi35ZCNLOWvueaWuei0puWPtyzlpIfms6gs5YiG57G7LOW4geen'
    'jQoyMDI2LTExLTE0IDEwOjIzOjAwLOa2iOi0uSzmlK/lh7osMzUuNjAsNjIyMjAyMTIzNDU2Nzg5'
    'MCzlubPlronpk7booYzlgqjok4TljaEs5YWo5a625L6/5Yip5bqXLCzljYjppJAs6aSQ6aWuLENO'
    'WQoyMDI2LTExLTE0IDA4OjAwOjAwLOW3pei1hCzmlLblhaUsMTIwMDAuMDAsNjIyMjAyMTIzNDU2'
    'Nzg5MCzlubPlronpk7booYzlgqjok4TljaEs5p+Q5p+Q56eR5oqA5pyJ6ZmQ5YWs5Y+4LCwxMeac'
    'iOW3pei1hCzlt6XotYQsQ05ZCjIwMjYvMTEvMTMgMTk6MDUs5raI6LS5LOaUr+WHuizvv6UxMjgu'
    'NTAsNjIyMjAyMTIzNDU2Nzg5MCzlubPlronpk7booYzlgqjok4TljaEs5Lqs5Lic5ZWG5Z+OLCzo'
    'tK3niaks6LSt54mpLENOWQoyMDI2MTExMjEwMTUwMCzmtojotLks5pSv5Ye6LDEyLDYyMjIwMjEy'
    'MzQ1Njc4OTAs5bmz5a6J6ZO26KGM5YKo6JOE5Y2hLOWcsOmTgSws6YCa5YukLCxDTlkKMjAyNi0x'
    'MS0xMSzmtojotLks5pSv5Ye6LGFiYyw2MjIyMDIxMjM0NTY3ODkwLOW5s+WuiemTtuihjOWCqOiT'
    'hOWNoSzlnY/ooYwsLOmHkeminemdnuazlSwsQ05ZCg==',
  'standard_gbk.csv':
    'vbvS18qxvOQsvbvS18Dg0M0sytXWp7e9z/IsvfC27izVy7unusUs1cu7p8P7s8YsttS3vbunw/ss'
    'ttS3vdXLusUssbjXoiy31sDgLLHS1tYKMjAyNi0xMS0xNCAxMDoyMzowMCzP+7fRLNans/YsMzUu'
    'NjAsNjIyMjAyMTIzNDU2Nzg5MCzGvbCy0vjQ0LSi0O6/qCzIq7zSsePA+7XqLCzO57LNLLLN0vss'
    'Q05ZCjIwMjYtMTEtMTQgMDg6MDA6MDAsuaTXyizK1cjrLDEyMDAwLjAwLDYyMjIwMjEyMzQ1Njc4'
    'OTAsxr2wstL40NC0otDuv6gsxLPEs7/GvLzT0M/euavLviwsMTHUwrmk18osuaTXyixDTlkKMjAy'
    'Ni8xMS8xMyAxOTowNSzP+7fRLNans/Yso6QxMjguNTAsNjIyMjAyMTIzNDU2Nzg5MCzGvbCy0vjQ'
    '0LSi0O6/qCy+qbarycyzxywsubrO7yy5us7vLENOWQoyMDI2MTExMjEwMTUwMCzP+7fRLNans/Ys'
    'MTIsNjIyMjAyMTIzNDU2Nzg5MCzGvbCy0vjQ0LSi0O6/qCy12Mz6LCzNqMfaLCxDTlkKMjAyNi0x'
    'MS0xMSzP+7fRLNans/YsYWJjLDYyMjIwMjEyMzQ1Njc4OTAsxr2wstL40NC0otDuv6gsu7XQ0Cws'
    'vfC27rfHt6gsLENOWQo=',
  'standard_bom.csv':
    '77u/5Lqk5piT5pe26Ze0LOS6pOaYk+exu+WeiyzmlLbmlK/mlrnlkJEs6YeR6aKdLOi0puaIt+WP'
    'tyzotKbmiLflkI3np7As5a+55pa55oi35ZCNLOWvueaWuei0puWPtyzlpIfms6gs5YiG57G7LOW4'
    'geenjQoyMDI2LTExLTE0IDEwOjIzOjAwLOa2iOi0uSzmlK/lh7osMzUuNjAsNjIyMjAyMTIzNDU2'
    'Nzg5MCzlubPlronpk7booYzlgqjok4TljaEs5YWo5a625L6/5Yip5bqXLCzljYjppJAs6aSQ6aWu'
    'LENOWQoyMDI2LTExLTE0IDA4OjAwOjAwLOW3pei1hCzmlLblhaUsMTIwMDAuMDAsNjIyMjAyMTIz'
    'NDU2Nzg5MCzlubPlronpk7booYzlgqjok4TljaEs5p+Q5p+Q56eR5oqA5pyJ6ZmQ5YWs5Y+4LCwx'
    'MeaciOW3pei1hCzlt6XotYQsQ05ZCjIwMjYvMTEvMTMgMTk6MDUs5raI6LS5LOaUr+WHuizvv6Ux'
    'MjguNTAsNjIyMjAyMTIzNDU2Nzg5MCzlubPlronpk7booYzlgqjok4TljaEs5Lqs5Lic5ZWG5Z+O'
    'LCzotK3niaks6LSt54mpLENOWQoyMDI2MTExMjEwMTUwMCzmtojotLks5pSv5Ye6LDEyLDYyMjIw'
    'MjEyMzQ1Njc4OTAs5bmz5a6J6ZO26KGM5YKo6JOE5Y2hLOWcsOmTgSws6YCa5YukLCxDTlkKMjAy'
    'Ni0xMS0xMSzmtojotLks5pSv5Ye6LGFiYyw2MjIyMDIxMjM0NTY3ODkwLOW5s+WuiemTtuihjOWC'
    'qOiThOWNoSzlnY/ooYwsLOmHkeminemdnuazlSwsQ05ZCg==',
  'semicolon.csv':
    '5Lqk5piT5pe26Ze0O+S6pOaYk+exu+WeizvmlLbmlK/mlrnlkJE76YeR6aKdO+i0puaIt+WPtzvo'
    'tKbmiLflkI3np7A75a+55pa55oi35ZCNO+WvueaWuei0puWPtzvlpIfms6g75YiG57G7O+W4geen'
    'jQoyMDI2LTExLTE0IDEwOjIzOjAwO+a2iOi0uTvmlK/lh7o7MzUuNjA7NjIyMjAyMTIzNDU2Nzg5'
    'MDvlubPlronpk7booYzlgqjok4TljaE75YWo5a625L6/5Yip5bqXOzvljYjppJA76aSQ6aWuO0NO'
    'WQoyMDI2LTExLTE0IDA4OjAwOjAwO+W3pei1hDvmlLblhaU7MTIwMDAuMDA7NjIyMjAyMTIzNDU2'
    'Nzg5MDvlubPlronpk7booYzlgqjok4TljaE75p+Q5p+Q56eR5oqA5pyJ6ZmQ5YWs5Y+4OzsxMeac'
    'iOW3pei1hDvlt6XotYQ7Q05ZCjIwMjYvMTEvMTMgMTk6MDU75raI6LS5O+aUr+WHujvvv6UxMjgu'
    'NTA7NjIyMjAyMTIzNDU2Nzg5MDvlubPlronpk7booYzlgqjok4TljaE75Lqs5Lic5ZWG5Z+OOzvo'
    'tK3niak76LSt54mpO0NOWQoyMDI2MTExMjEwMTUwMDvmtojotLk75pSv5Ye6OzEyOzYyMjIwMjEy'
    'MzQ1Njc4OTA75bmz5a6J6ZO26KGM5YKo6JOE5Y2hO+WcsOmTgTs76YCa5YukOztDTlkKMjAyNi0x'
    'MS0xMTvmtojotLk75pSv5Ye6O2FiYzs2MjIyMDIxMjM0NTY3ODkwO+W5s+WuiemTtuihjOWCqOiT'
    'hOWNoTvlnY/ooYw7O+mHkeminemdnuazlTs7Q05ZCg==',
  'sample.ofx':
    'T0ZYSEVBREVSOjEwMApEQVRBOk9GWFNHTUwKVkVSU0lPTjoxMDIKCjxPRlg+CjxCQU5LTVNHU1JT'
    'VjE+CjxTVE1UVFJOUlM+CjxTVE1UUlM+CjxDVVJERUY+Q05ZCjxCQU5LQUNDVEZST00+CjxCQU5L'
    'SUQ+MzA3CjxBQ0NUSUQ+NjIyMjAyMTIzNDU2Nzg5MAo8QUNDVFRZUEU+Q0hFQ0tJTkcKPC9CQU5L'
    'QUNDVEZST00+CjxCQU5LVFJBTkxJU1Q+CjxTVE1UVFJOPgo8VFJOVFlQRT5ERUJJVAo8RFRQT1NU'
    'RUQ+MjAyNjExMTQxMDIzMDBbKzg6Q1NUXQo8VFJOQU1UPi0zNS42MAo8RklUSUQ+MQo8TkFNRT7l'
    'hajlrrbkvr/liKnlupcKPE1FTU8+5Y2I6aSQCjwvU1RNVFRSTj4KPFNUTVRUUk4+CjxUUk5UWVBF'
    'PkNSRURJVAo8RFRQT1NURUQ+MjAyNjExMTQwODAwMDAKPFRSTkFNVD4xMjAwMC4wMAo8RklUSUQ+'
    'Mgo8TkFNRT7mn5Dmn5Dnp5HmioDmnInpmZDlhazlj7gKPE1FTU8+MTHmnIjlt6XotYQKPC9TVE1U'
    'VFJOPgo8L0JBTktUUkFOTElTVD4KPExFREdFUkJBTD48QkFMQU1UPjEyMzQ1LjY3PERUQVNPRj4y'
    'MDI2MTExNDEyMDAwMDwvTEVER0VSQkFMPgo8L1NUTVRSUz4KPC9TVE1UVFJOUlM+CjwvQkFOS01T'
    'R1NSU1YxPgo8L09GWD4K',
};

/// 按名称读取夹具字节；未知名称抛 StateError。
Uint8List fixtureBytes(String name) {
  final raw = _fixtures[name];
  if (raw == null) {
    throw StateError('未登记的测试夹具：$name');
  }
  return base64Decode(raw);
}
