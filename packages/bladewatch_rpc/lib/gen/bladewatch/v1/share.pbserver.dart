// This is a generated file - do not edit.
//
// Generated from bladewatch/v1/share.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'package:bladewatch_rpc/gen/bladewatch/v1/share.pb.dart' as $0;
import 'package:bladewatch_rpc/gen/bladewatch/v1/share.pbjson.dart';

export 'package:bladewatch_rpc/gen/bladewatch/v1/share.pb.dart';

abstract class ShareServiceBase extends $pb.GeneratedService {
  $async.Future<$0.GetShareStatusResponse> getShareStatus(
      $pb.ServerContext ctx, $0.GetShareStatusRequest request);
  $async.Future<$0.PairShareServerResponse> pairShareServer(
      $pb.ServerContext ctx, $0.PairShareServerRequest request);
  $async.Future<$0.UnpairShareServerResponse> unpairShareServer(
      $pb.ServerContext ctx, $0.UnpairShareServerRequest request);
  $async.Future<$0.StartShareResponse> startShare(
      $pb.ServerContext ctx, $0.StartShareRequest request);
  $async.Future<$0.StopShareResponse> stopShare(
      $pb.ServerContext ctx, $0.StopShareRequest request);
  $async.Future<$0.SyncShareResponse> syncShare(
      $pb.ServerContext ctx, $0.SyncShareRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'GetShareStatus':
        return $0.GetShareStatusRequest();
      case 'PairShareServer':
        return $0.PairShareServerRequest();
      case 'UnpairShareServer':
        return $0.UnpairShareServerRequest();
      case 'StartShare':
        return $0.StartShareRequest();
      case 'StopShare':
        return $0.StopShareRequest();
      case 'SyncShare':
        return $0.SyncShareRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'GetShareStatus':
        return getShareStatus(ctx, request as $0.GetShareStatusRequest);
      case 'PairShareServer':
        return pairShareServer(ctx, request as $0.PairShareServerRequest);
      case 'UnpairShareServer':
        return unpairShareServer(ctx, request as $0.UnpairShareServerRequest);
      case 'StartShare':
        return startShare(ctx, request as $0.StartShareRequest);
      case 'StopShare':
        return stopShare(ctx, request as $0.StopShareRequest);
      case 'SyncShare':
        return syncShare(ctx, request as $0.SyncShareRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => ShareServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => ShareServiceBase$messageJson;
}
