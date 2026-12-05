// Hand-written Connect RPC wrapper for bladewatch.v1.ShareService (BladeWatch-1ux8.6): live trip
// location sharing through the owner's share server. One thin method per RPC: encode the request
// via toProto3Json(), POST through RpcTransport, decode the response the same way.
import 'package:bladewatch_rpc/gen/bladewatch/v1/share.pb.dart';
import 'package:bladewatch_rpc/rpc/rpc_transport.dart';

class ShareServiceClient {
  final RpcTransport _transport;

  const ShareServiceClient(this._transport);

  Future<GetShareStatusResponse> getShareStatus(GetShareStatusRequest request) => _transport.call(
        'ShareService',
        'GetShareStatus',
        request,
        (json) => GetShareStatusResponse()..mergeFromProto3Json(json ?? const {}, ignoreUnknownFields: true),
      );

  Future<PairShareServerResponse> pairShareServer(PairShareServerRequest request) => _transport.call(
        'ShareService',
        'PairShareServer',
        request,
        (json) => PairShareServerResponse()..mergeFromProto3Json(json ?? const {}, ignoreUnknownFields: true),
      );

  Future<UnpairShareServerResponse> unpairShareServer(UnpairShareServerRequest request) => _transport.call(
        'ShareService',
        'UnpairShareServer',
        request,
        (json) => UnpairShareServerResponse()..mergeFromProto3Json(json ?? const {}, ignoreUnknownFields: true),
      );

  Future<StartShareResponse> startShare(StartShareRequest request) => _transport.call(
        'ShareService',
        'StartShare',
        request,
        (json) => StartShareResponse()..mergeFromProto3Json(json ?? const {}, ignoreUnknownFields: true),
      );

  Future<StopShareResponse> stopShare(StopShareRequest request) => _transport.call(
        'ShareService',
        'StopShare',
        request,
        (json) => StopShareResponse()..mergeFromProto3Json(json ?? const {}, ignoreUnknownFields: true),
      );

  Future<SyncShareResponse> syncShare(SyncShareRequest request) => _transport.call(
        'ShareService',
        'SyncShare',
        request,
        (json) => SyncShareResponse()..mergeFromProto3Json(json ?? const {}, ignoreUnknownFields: true),
      );
}
