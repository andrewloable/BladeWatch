import 'package:flutter_test/flutter_test.dart';
import 'package:bladewatch_rpc/gen/bladewatch/v1/share.pb.dart';
import 'package:bladewatch_rpc/rpc/services/share_service_client.dart';

import 'package:bladewatch_rpc/testing/fake_rpc_client.dart';

void main() {
  group('ShareServiceClient', () {
    late FakeRpcClient fake;
    late ShareServiceClient client;
    final status = <String, dynamic>{
      'paired': true,
      'serverUrl': 'https://share.example.com',
      'shareActive': true,
      'shareUrl': 'https://share.example.com/s/abc',
      'lastUploadMs': '1796000000000',
      'lastError': '',
    };

    setUp(() {
      fake = FakeRpcClient();
      client = ShareServiceClient(fake);
    });

    test('getShareStatus decodes the status', () async {
      fake.stubJson('ShareService', 'GetShareStatus', {'status': status});
      final r = await client.getShareStatus(GetShareStatusRequest());
      expect(r.status.paired, isTrue);
      expect(r.status.shareUrl, 'https://share.example.com/s/abc');
      expect(r.status.lastUploadMs.toInt(), 1796000000000);
      expect(fake.calls.single.method, 'GetShareStatus');
    });

    test('pairShareServer sends the address and code', () async {
      fake.stubJson('ShareService', 'PairShareServer', {'success': false, 'error': 'invalid_code', 'status': status});
      final r = await client.pairShareServer(PairShareServerRequest(serverUrl: 'https://share.example.com', code: 'ABCD-2345'));
      expect(r.success, isFalse);
      expect(r.error, 'invalid_code');
      final req = fake.calls.single.request as PairShareServerRequest;
      expect(req.code, 'ABCD-2345');
    });

    test('unpairShareServer, startShare and stopShare call their methods', () async {
      fake.stubJson('ShareService', 'UnpairShareServer', {'status': status});
      fake.stubJson('ShareService', 'StartShare', {'success': true, 'url': 'https://share.example.com/s/abc', 'status': status});
      fake.stubJson('ShareService', 'StopShare', {'status': status});
      await client.unpairShareServer(UnpairShareServerRequest());
      final started = await client.startShare(StartShareRequest());
      await client.stopShare(StopShareRequest());
      expect(started.url, 'https://share.example.com/s/abc');
      expect(fake.calls.map((c) => c.method), ['UnpairShareServer', 'StartShare', 'StopShare']);
    });

    test('syncShare calls SyncShare and decodes the result', () async {
      fake.stubJson('ShareService', 'SyncShare', {'success': false, 'error': 'unreachable', 'status': status});
      final r = await client.syncShare(SyncShareRequest());
      expect(r.success, isFalse);
      expect(r.error, 'unreachable');
      expect(fake.calls.single.method, 'SyncShare');
    });
  });
}
