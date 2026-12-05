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

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class ShareStatus extends $pb.GeneratedMessage {
  factory ShareStatus({
    $core.bool? paired,
    $core.String? serverUrl,
    $core.bool? shareActive,
    $core.String? shareUrl,
    $fixnum.Int64? lastUploadMs,
    $core.String? lastError,
  }) {
    final result = ShareStatus._();
    if (paired != null) result.paired = paired;
    if (serverUrl != null) result.serverUrl = serverUrl;
    if (shareActive != null) result.shareActive = shareActive;
    if (shareUrl != null) result.shareUrl = shareUrl;
    if (lastUploadMs != null) result.lastUploadMs = lastUploadMs;
    if (lastError != null) result.lastError = lastError;
    return result;
  }

  ShareStatus._();

  factory ShareStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShareStatus()..mergeFromBuffer(data, registry);
  factory ShareStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ShareStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ShareStatus',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'bladewatch.v1'),
      createEmptyInstance: ShareStatus.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'paired')
    ..aOS(2, _omitFieldNames ? '' : 'serverUrl')
    ..aOB(3, _omitFieldNames ? '' : 'shareActive')
    ..aOS(4, _omitFieldNames ? '' : 'shareUrl')
    ..aInt64(5, _omitFieldNames ? '' : 'lastUploadMs')
    ..aOS(6, _omitFieldNames ? '' : 'lastError')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShareStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShareStatus copyWith(void Function(ShareStatus) updates) =>
      super.copyWith((message) => updates(message as ShareStatus))
          as ShareStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ShareStatus() / ShareStatus.new instead')
  static ShareStatus create() => ShareStatus._();
  static $pb.GeneratedMessage $_createMessage() => ShareStatus._();
  @$core.override
  ShareStatus createEmptyInstance() => ShareStatus._();
  @$core.pragma('dart2js:noInline')
  static ShareStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ShareStatus>(
          ShareStatus.$_createMessage);
  static ShareStatus? _defaultInstance;

  /// The car holds a token for a share server.
  @$pb.TagNumber(1)
  $core.bool get paired => $_getBF(0);
  @$pb.TagNumber(1)
  set paired($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPaired() => $_has(0);
  @$pb.TagNumber(1)
  void clearPaired() => $_clearField(1);

  /// The server's address as the owner entered it (an origin, e.g. https://share.example.com).
  @$pb.TagNumber(2)
  $core.String get serverUrl => $_getSZ(1);
  @$pb.TagNumber(2)
  set serverUrl($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasServerUrl() => $_has(1);
  @$pb.TagNumber(2)
  void clearServerUrl() => $_clearField(2);

  /// A share is running: its link works.
  @$pb.TagNumber(3)
  $core.bool get shareActive => $_getBF(2);
  @$pb.TagNumber(3)
  set shareActive($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasShareActive() => $_has(2);
  @$pb.TagNumber(3)
  void clearShareActive() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get shareUrl => $_getSZ(3);
  @$pb.TagNumber(4)
  set shareUrl($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasShareUrl() => $_has(3);
  @$pb.TagNumber(4)
  void clearShareUrl() => $_clearField(4);

  /// When the server last acknowledged an upload; 0 when none yet.
  @$pb.TagNumber(5)
  $fixnum.Int64 get lastUploadMs => $_getI64(4);
  @$pb.TagNumber(5)
  set lastUploadMs($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasLastUploadMs() => $_has(4);
  @$pb.TagNumber(5)
  void clearLastUploadMs() => $_clearField(5);

  /// The last upload or pairing failure as a code (see the *_response error codes), "" when none.
  @$pb.TagNumber(6)
  $core.String get lastError => $_getSZ(5);
  @$pb.TagNumber(6)
  set lastError($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasLastError() => $_has(5);
  @$pb.TagNumber(6)
  void clearLastError() => $_clearField(6);
}

class GetShareStatusRequest extends $pb.GeneratedMessage {
  factory GetShareStatusRequest() => GetShareStatusRequest._();

  GetShareStatusRequest._();

  factory GetShareStatusRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetShareStatusRequest()..mergeFromBuffer(data, registry);
  factory GetShareStatusRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetShareStatusRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetShareStatusRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'bladewatch.v1'),
      createEmptyInstance: GetShareStatusRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetShareStatusRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetShareStatusRequest copyWith(
          void Function(GetShareStatusRequest) updates) =>
      super.copyWith((message) => updates(message as GetShareStatusRequest))
          as GetShareStatusRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetShareStatusRequest() / GetShareStatusRequest.new instead')
  static GetShareStatusRequest create() => GetShareStatusRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetShareStatusRequest._();
  @$core.override
  GetShareStatusRequest createEmptyInstance() => GetShareStatusRequest._();
  @$core.pragma('dart2js:noInline')
  static GetShareStatusRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetShareStatusRequest>(
          GetShareStatusRequest.$_createMessage);
  static GetShareStatusRequest? _defaultInstance;
}

class GetShareStatusResponse extends $pb.GeneratedMessage {
  factory GetShareStatusResponse({
    ShareStatus? status,
  }) {
    final result = GetShareStatusResponse._();
    if (status != null) result.status = status;
    return result;
  }

  GetShareStatusResponse._();

  factory GetShareStatusResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetShareStatusResponse()..mergeFromBuffer(data, registry);
  factory GetShareStatusResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetShareStatusResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetShareStatusResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'bladewatch.v1'),
      createEmptyInstance: GetShareStatusResponse.$_createMessage)
    ..aOM<ShareStatus>(1, _omitFieldNames ? '' : 'status',
        subBuilder: ShareStatus.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetShareStatusResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetShareStatusResponse copyWith(
          void Function(GetShareStatusResponse) updates) =>
      super.copyWith((message) => updates(message as GetShareStatusResponse))
          as GetShareStatusResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetShareStatusResponse() / GetShareStatusResponse.new instead')
  static GetShareStatusResponse create() => GetShareStatusResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetShareStatusResponse._();
  @$core.override
  GetShareStatusResponse createEmptyInstance() => GetShareStatusResponse._();
  @$core.pragma('dart2js:noInline')
  static GetShareStatusResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetShareStatusResponse>(
          GetShareStatusResponse.$_createMessage);
  static GetShareStatusResponse? _defaultInstance;

  @$pb.TagNumber(1)
  ShareStatus get status => $_getN(0);
  @$pb.TagNumber(1)
  set status(ShareStatus value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
  @$pb.TagNumber(1)
  ShareStatus ensureStatus() => $_ensure(0);
}

class PairShareServerRequest extends $pb.GeneratedMessage {
  factory PairShareServerRequest({
    $core.String? serverUrl,
    $core.String? code,
  }) {
    final result = PairShareServerRequest._();
    if (serverUrl != null) result.serverUrl = serverUrl;
    if (code != null) result.code = code;
    return result;
  }

  PairShareServerRequest._();

  factory PairShareServerRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PairShareServerRequest()..mergeFromBuffer(data, registry);
  factory PairShareServerRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PairShareServerRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PairShareServerRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'bladewatch.v1'),
      createEmptyInstance: PairShareServerRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'serverUrl')
    ..aOS(2, _omitFieldNames ? '' : 'code')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PairShareServerRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PairShareServerRequest copyWith(
          void Function(PairShareServerRequest) updates) =>
      super.copyWith((message) => updates(message as PairShareServerRequest))
          as PairShareServerRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PairShareServerRequest() / PairShareServerRequest.new instead')
  static PairShareServerRequest create() => PairShareServerRequest._();
  static $pb.GeneratedMessage $_createMessage() => PairShareServerRequest._();
  @$core.override
  PairShareServerRequest createEmptyInstance() => PairShareServerRequest._();
  @$core.pragma('dart2js:noInline')
  static PairShareServerRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PairShareServerRequest>(
          PairShareServerRequest.$_createMessage);
  static PairShareServerRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get serverUrl => $_getSZ(0);
  @$pb.TagNumber(1)
  set serverUrl($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasServerUrl() => $_has(0);
  @$pb.TagNumber(1)
  void clearServerUrl() => $_clearField(1);

  /// The pairing code from the server's admin page (XXXX-XXXX).
  @$pb.TagNumber(2)
  $core.String get code => $_getSZ(1);
  @$pb.TagNumber(2)
  set code($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCode() => $_has(1);
  @$pb.TagNumber(2)
  void clearCode() => $_clearField(2);
}

/// error codes: "insecure_url" (not https), "bad_url", "invalid_code", "unreachable",
/// "server_error".
class PairShareServerResponse extends $pb.GeneratedMessage {
  factory PairShareServerResponse({
    $core.bool? success,
    $core.String? error,
    ShareStatus? status,
  }) {
    final result = PairShareServerResponse._();
    if (success != null) result.success = success;
    if (error != null) result.error = error;
    if (status != null) result.status = status;
    return result;
  }

  PairShareServerResponse._();

  factory PairShareServerResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PairShareServerResponse()..mergeFromBuffer(data, registry);
  factory PairShareServerResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PairShareServerResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PairShareServerResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'bladewatch.v1'),
      createEmptyInstance: PairShareServerResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'success')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..aOM<ShareStatus>(3, _omitFieldNames ? '' : 'status',
        subBuilder: ShareStatus.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PairShareServerResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PairShareServerResponse copyWith(
          void Function(PairShareServerResponse) updates) =>
      super.copyWith((message) => updates(message as PairShareServerResponse))
          as PairShareServerResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use PairShareServerResponse() / PairShareServerResponse.new instead')
  static PairShareServerResponse create() => PairShareServerResponse._();
  static $pb.GeneratedMessage $_createMessage() => PairShareServerResponse._();
  @$core.override
  PairShareServerResponse createEmptyInstance() => PairShareServerResponse._();
  @$core.pragma('dart2js:noInline')
  static PairShareServerResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PairShareServerResponse>(
          PairShareServerResponse.$_createMessage);
  static PairShareServerResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get success => $_getBF(0);
  @$pb.TagNumber(1)
  set success($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSuccess() => $_has(0);
  @$pb.TagNumber(1)
  void clearSuccess() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);

  @$pb.TagNumber(3)
  ShareStatus get status => $_getN(2);
  @$pb.TagNumber(3)
  set status(ShareStatus value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasStatus() => $_has(2);
  @$pb.TagNumber(3)
  void clearStatus() => $_clearField(3);
  @$pb.TagNumber(3)
  ShareStatus ensureStatus() => $_ensure(2);
}

class UnpairShareServerRequest extends $pb.GeneratedMessage {
  factory UnpairShareServerRequest() => UnpairShareServerRequest._();

  UnpairShareServerRequest._();

  factory UnpairShareServerRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnpairShareServerRequest()..mergeFromBuffer(data, registry);
  factory UnpairShareServerRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnpairShareServerRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UnpairShareServerRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'bladewatch.v1'),
      createEmptyInstance: UnpairShareServerRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnpairShareServerRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnpairShareServerRequest copyWith(
          void Function(UnpairShareServerRequest) updates) =>
      super.copyWith((message) => updates(message as UnpairShareServerRequest))
          as UnpairShareServerRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UnpairShareServerRequest() / UnpairShareServerRequest.new instead')
  static UnpairShareServerRequest create() => UnpairShareServerRequest._();
  static $pb.GeneratedMessage $_createMessage() => UnpairShareServerRequest._();
  @$core.override
  UnpairShareServerRequest createEmptyInstance() =>
      UnpairShareServerRequest._();
  @$core.pragma('dart2js:noInline')
  static UnpairShareServerRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UnpairShareServerRequest>(
          UnpairShareServerRequest.$_createMessage);
  static UnpairShareServerRequest? _defaultInstance;
}

class UnpairShareServerResponse extends $pb.GeneratedMessage {
  factory UnpairShareServerResponse({
    ShareStatus? status,
  }) {
    final result = UnpairShareServerResponse._();
    if (status != null) result.status = status;
    return result;
  }

  UnpairShareServerResponse._();

  factory UnpairShareServerResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnpairShareServerResponse()..mergeFromBuffer(data, registry);
  factory UnpairShareServerResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      UnpairShareServerResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UnpairShareServerResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'bladewatch.v1'),
      createEmptyInstance: UnpairShareServerResponse.$_createMessage)
    ..aOM<ShareStatus>(1, _omitFieldNames ? '' : 'status',
        subBuilder: ShareStatus.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnpairShareServerResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UnpairShareServerResponse copyWith(
          void Function(UnpairShareServerResponse) updates) =>
      super.copyWith((message) => updates(message as UnpairShareServerResponse))
          as UnpairShareServerResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use UnpairShareServerResponse() / UnpairShareServerResponse.new instead')
  static UnpairShareServerResponse create() => UnpairShareServerResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      UnpairShareServerResponse._();
  @$core.override
  UnpairShareServerResponse createEmptyInstance() =>
      UnpairShareServerResponse._();
  @$core.pragma('dart2js:noInline')
  static UnpairShareServerResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UnpairShareServerResponse>(
          UnpairShareServerResponse.$_createMessage);
  static UnpairShareServerResponse? _defaultInstance;

  @$pb.TagNumber(1)
  ShareStatus get status => $_getN(0);
  @$pb.TagNumber(1)
  set status(ShareStatus value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
  @$pb.TagNumber(1)
  ShareStatus ensureStatus() => $_ensure(0);
}

class StartShareRequest extends $pb.GeneratedMessage {
  factory StartShareRequest() => StartShareRequest._();

  StartShareRequest._();

  factory StartShareRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartShareRequest()..mergeFromBuffer(data, registry);
  factory StartShareRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartShareRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartShareRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'bladewatch.v1'),
      createEmptyInstance: StartShareRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartShareRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartShareRequest copyWith(void Function(StartShareRequest) updates) =>
      super.copyWith((message) => updates(message as StartShareRequest))
          as StartShareRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StartShareRequest() / StartShareRequest.new instead')
  static StartShareRequest create() => StartShareRequest._();
  static $pb.GeneratedMessage $_createMessage() => StartShareRequest._();
  @$core.override
  StartShareRequest createEmptyInstance() => StartShareRequest._();
  @$core.pragma('dart2js:noInline')
  static StartShareRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<StartShareRequest>(
          StartShareRequest.$_createMessage);
  static StartShareRequest? _defaultInstance;
}

/// error codes: "not_paired", "no_manual_trip", "unauthorized" (the server revoked this car),
/// "unreachable", "server_error". A share already running answers success with its url.
class StartShareResponse extends $pb.GeneratedMessage {
  factory StartShareResponse({
    $core.bool? success,
    $core.String? error,
    $core.String? url,
    ShareStatus? status,
  }) {
    final result = StartShareResponse._();
    if (success != null) result.success = success;
    if (error != null) result.error = error;
    if (url != null) result.url = url;
    if (status != null) result.status = status;
    return result;
  }

  StartShareResponse._();

  factory StartShareResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartShareResponse()..mergeFromBuffer(data, registry);
  factory StartShareResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StartShareResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StartShareResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'bladewatch.v1'),
      createEmptyInstance: StartShareResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'success')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..aOS(3, _omitFieldNames ? '' : 'url')
    ..aOM<ShareStatus>(4, _omitFieldNames ? '' : 'status',
        subBuilder: ShareStatus.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartShareResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StartShareResponse copyWith(void Function(StartShareResponse) updates) =>
      super.copyWith((message) => updates(message as StartShareResponse))
          as StartShareResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StartShareResponse() / StartShareResponse.new instead')
  static StartShareResponse create() => StartShareResponse._();
  static $pb.GeneratedMessage $_createMessage() => StartShareResponse._();
  @$core.override
  StartShareResponse createEmptyInstance() => StartShareResponse._();
  @$core.pragma('dart2js:noInline')
  static StartShareResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StartShareResponse>(
          StartShareResponse.$_createMessage);
  static StartShareResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get success => $_getBF(0);
  @$pb.TagNumber(1)
  set success($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSuccess() => $_has(0);
  @$pb.TagNumber(1)
  void clearSuccess() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get url => $_getSZ(2);
  @$pb.TagNumber(3)
  set url($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUrl() => $_has(2);
  @$pb.TagNumber(3)
  void clearUrl() => $_clearField(3);

  @$pb.TagNumber(4)
  ShareStatus get status => $_getN(3);
  @$pb.TagNumber(4)
  set status(ShareStatus value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasStatus() => $_has(3);
  @$pb.TagNumber(4)
  void clearStatus() => $_clearField(4);
  @$pb.TagNumber(4)
  ShareStatus ensureStatus() => $_ensure(3);
}

class StopShareRequest extends $pb.GeneratedMessage {
  factory StopShareRequest() => StopShareRequest._();

  StopShareRequest._();

  factory StopShareRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StopShareRequest()..mergeFromBuffer(data, registry);
  factory StopShareRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StopShareRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StopShareRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'bladewatch.v1'),
      createEmptyInstance: StopShareRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StopShareRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StopShareRequest copyWith(void Function(StopShareRequest) updates) =>
      super.copyWith((message) => updates(message as StopShareRequest))
          as StopShareRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StopShareRequest() / StopShareRequest.new instead')
  static StopShareRequest create() => StopShareRequest._();
  static $pb.GeneratedMessage $_createMessage() => StopShareRequest._();
  @$core.override
  StopShareRequest createEmptyInstance() => StopShareRequest._();
  @$core.pragma('dart2js:noInline')
  static StopShareRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<StopShareRequest>(
          StopShareRequest.$_createMessage);
  static StopShareRequest? _defaultInstance;
}

class StopShareResponse extends $pb.GeneratedMessage {
  factory StopShareResponse({
    ShareStatus? status,
  }) {
    final result = StopShareResponse._();
    if (status != null) result.status = status;
    return result;
  }

  StopShareResponse._();

  factory StopShareResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StopShareResponse()..mergeFromBuffer(data, registry);
  factory StopShareResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StopShareResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StopShareResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'bladewatch.v1'),
      createEmptyInstance: StopShareResponse.$_createMessage)
    ..aOM<ShareStatus>(1, _omitFieldNames ? '' : 'status',
        subBuilder: ShareStatus.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StopShareResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StopShareResponse copyWith(void Function(StopShareResponse) updates) =>
      super.copyWith((message) => updates(message as StopShareResponse))
          as StopShareResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use StopShareResponse() / StopShareResponse.new instead')
  static StopShareResponse create() => StopShareResponse._();
  static $pb.GeneratedMessage $_createMessage() => StopShareResponse._();
  @$core.override
  StopShareResponse createEmptyInstance() => StopShareResponse._();
  @$core.pragma('dart2js:noInline')
  static StopShareResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<StopShareResponse>(
          StopShareResponse.$_createMessage);
  static StopShareResponse? _defaultInstance;

  @$pb.TagNumber(1)
  ShareStatus get status => $_getN(0);
  @$pb.TagNumber(1)
  set status(ShareStatus value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
  @$pb.TagNumber(1)
  ShareStatus ensureStatus() => $_ensure(0);
}

/// Sync now (BladeWatch-1ux8.17): upload every point the server has not acknowledged right away,
/// without waiting for the 10 s interval or the retry delay.
class SyncShareRequest extends $pb.GeneratedMessage {
  factory SyncShareRequest() => SyncShareRequest._();

  SyncShareRequest._();

  factory SyncShareRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SyncShareRequest()..mergeFromBuffer(data, registry);
  factory SyncShareRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SyncShareRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SyncShareRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'bladewatch.v1'),
      createEmptyInstance: SyncShareRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncShareRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncShareRequest copyWith(void Function(SyncShareRequest) updates) =>
      super.copyWith((message) => updates(message as SyncShareRequest))
          as SyncShareRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SyncShareRequest() / SyncShareRequest.new instead')
  static SyncShareRequest create() => SyncShareRequest._();
  static $pb.GeneratedMessage $_createMessage() => SyncShareRequest._();
  @$core.override
  SyncShareRequest createEmptyInstance() => SyncShareRequest._();
  @$core.pragma('dart2js:noInline')
  static SyncShareRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SyncShareRequest>(
          SyncShareRequest.$_createMessage);
  static SyncShareRequest? _defaultInstance;
}

/// error codes: "not_paired", "no_share" (no share is running), "unauthorized" and "not_found" (the
/// server ended the share: it stops), "unreachable", "server_error". Nothing waiting is a success.
class SyncShareResponse extends $pb.GeneratedMessage {
  factory SyncShareResponse({
    $core.bool? success,
    $core.String? error,
    ShareStatus? status,
  }) {
    final result = SyncShareResponse._();
    if (success != null) result.success = success;
    if (error != null) result.error = error;
    if (status != null) result.status = status;
    return result;
  }

  SyncShareResponse._();

  factory SyncShareResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SyncShareResponse()..mergeFromBuffer(data, registry);
  factory SyncShareResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SyncShareResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SyncShareResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'bladewatch.v1'),
      createEmptyInstance: SyncShareResponse.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'success')
    ..aOS(2, _omitFieldNames ? '' : 'error')
    ..aOM<ShareStatus>(3, _omitFieldNames ? '' : 'status',
        subBuilder: ShareStatus.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncShareResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncShareResponse copyWith(void Function(SyncShareResponse) updates) =>
      super.copyWith((message) => updates(message as SyncShareResponse))
          as SyncShareResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SyncShareResponse() / SyncShareResponse.new instead')
  static SyncShareResponse create() => SyncShareResponse._();
  static $pb.GeneratedMessage $_createMessage() => SyncShareResponse._();
  @$core.override
  SyncShareResponse createEmptyInstance() => SyncShareResponse._();
  @$core.pragma('dart2js:noInline')
  static SyncShareResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SyncShareResponse>(
          SyncShareResponse.$_createMessage);
  static SyncShareResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get success => $_getBF(0);
  @$pb.TagNumber(1)
  set success($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSuccess() => $_has(0);
  @$pb.TagNumber(1)
  void clearSuccess() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get error => $_getSZ(1);
  @$pb.TagNumber(2)
  set error($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasError() => $_has(1);
  @$pb.TagNumber(2)
  void clearError() => $_clearField(2);

  @$pb.TagNumber(3)
  ShareStatus get status => $_getN(2);
  @$pb.TagNumber(3)
  set status(ShareStatus value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasStatus() => $_has(2);
  @$pb.TagNumber(3)
  void clearStatus() => $_clearField(3);
  @$pb.TagNumber(3)
  ShareStatus ensureStatus() => $_ensure(2);
}

/// ShareService: live trip location sharing through the owner's own share server
/// (BladeWatch-1ux8). The car pairs with the server once (a code from the server's admin page),
/// then, while a MANUAL trip is open, the owner can share it: the car uploads the trip's track and
/// live positions, and the server shows them at a link anyone can open. The link ends with the trip.
/// The wire contract with the server is share/API.md.
class ShareServiceApi {
  final $pb.RpcClient _client;

  ShareServiceApi(this._client);

  $async.Future<GetShareStatusResponse> getShareStatus(
          $pb.ClientContext? ctx, GetShareStatusRequest request) =>
      _client.invoke<GetShareStatusResponse>(ctx, 'ShareService',
          'GetShareStatus', request, GetShareStatusResponse());
  $async.Future<PairShareServerResponse> pairShareServer(
          $pb.ClientContext? ctx, PairShareServerRequest request) =>
      _client.invoke<PairShareServerResponse>(ctx, 'ShareService',
          'PairShareServer', request, PairShareServerResponse());
  $async.Future<UnpairShareServerResponse> unpairShareServer(
          $pb.ClientContext? ctx, UnpairShareServerRequest request) =>
      _client.invoke<UnpairShareServerResponse>(ctx, 'ShareService',
          'UnpairShareServer', request, UnpairShareServerResponse());
  $async.Future<StartShareResponse> startShare(
          $pb.ClientContext? ctx, StartShareRequest request) =>
      _client.invoke<StartShareResponse>(
          ctx, 'ShareService', 'StartShare', request, StartShareResponse());
  $async.Future<StopShareResponse> stopShare(
          $pb.ClientContext? ctx, StopShareRequest request) =>
      _client.invoke<StopShareResponse>(
          ctx, 'ShareService', 'StopShare', request, StopShareResponse());
  $async.Future<SyncShareResponse> syncShare(
          $pb.ClientContext? ctx, SyncShareRequest request) =>
      _client.invoke<SyncShareResponse>(
          ctx, 'ShareService', 'SyncShare', request, SyncShareResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
