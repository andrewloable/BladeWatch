// This is a generated file - do not edit.
//
// Generated from bladewatch/v1/share.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use shareStatusDescriptor instead')
const ShareStatus$json = {
  '1': 'ShareStatus',
  '2': [
    {'1': 'paired', '3': 1, '4': 1, '5': 8, '10': 'paired'},
    {'1': 'server_url', '3': 2, '4': 1, '5': 9, '10': 'serverUrl'},
    {'1': 'share_active', '3': 3, '4': 1, '5': 8, '10': 'shareActive'},
    {'1': 'share_url', '3': 4, '4': 1, '5': 9, '10': 'shareUrl'},
    {'1': 'last_upload_ms', '3': 5, '4': 1, '5': 3, '10': 'lastUploadMs'},
    {'1': 'last_error', '3': 6, '4': 1, '5': 9, '10': 'lastError'},
  ],
};

/// Descriptor for `ShareStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List shareStatusDescriptor = $convert.base64Decode(
    'CgtTaGFyZVN0YXR1cxIWCgZwYWlyZWQYASABKAhSBnBhaXJlZBIdCgpzZXJ2ZXJfdXJsGAIgAS'
    'gJUglzZXJ2ZXJVcmwSIQoMc2hhcmVfYWN0aXZlGAMgASgIUgtzaGFyZUFjdGl2ZRIbCglzaGFy'
    'ZV91cmwYBCABKAlSCHNoYXJlVXJsEiQKDmxhc3RfdXBsb2FkX21zGAUgASgDUgxsYXN0VXBsb2'
    'FkTXMSHQoKbGFzdF9lcnJvchgGIAEoCVIJbGFzdEVycm9y');

@$core.Deprecated('Use getShareStatusRequestDescriptor instead')
const GetShareStatusRequest$json = {
  '1': 'GetShareStatusRequest',
};

/// Descriptor for `GetShareStatusRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getShareStatusRequestDescriptor =
    $convert.base64Decode('ChVHZXRTaGFyZVN0YXR1c1JlcXVlc3Q=');

@$core.Deprecated('Use getShareStatusResponseDescriptor instead')
const GetShareStatusResponse$json = {
  '1': 'GetShareStatusResponse',
  '2': [
    {
      '1': 'status',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.bladewatch.v1.ShareStatus',
      '10': 'status'
    },
  ],
};

/// Descriptor for `GetShareStatusResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getShareStatusResponseDescriptor =
    $convert.base64Decode(
        'ChZHZXRTaGFyZVN0YXR1c1Jlc3BvbnNlEjIKBnN0YXR1cxgBIAEoCzIaLmJsYWRld2F0Y2gudj'
        'EuU2hhcmVTdGF0dXNSBnN0YXR1cw==');

@$core.Deprecated('Use pairShareServerRequestDescriptor instead')
const PairShareServerRequest$json = {
  '1': 'PairShareServerRequest',
  '2': [
    {'1': 'server_url', '3': 1, '4': 1, '5': 9, '10': 'serverUrl'},
    {'1': 'code', '3': 2, '4': 1, '5': 9, '10': 'code'},
  ],
};

/// Descriptor for `PairShareServerRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pairShareServerRequestDescriptor =
    $convert.base64Decode(
        'ChZQYWlyU2hhcmVTZXJ2ZXJSZXF1ZXN0Eh0KCnNlcnZlcl91cmwYASABKAlSCXNlcnZlclVybB'
        'ISCgRjb2RlGAIgASgJUgRjb2Rl');

@$core.Deprecated('Use pairShareServerResponseDescriptor instead')
const PairShareServerResponse$json = {
  '1': 'PairShareServerResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '10': 'success'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
    {
      '1': 'status',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.bladewatch.v1.ShareStatus',
      '10': 'status'
    },
  ],
};

/// Descriptor for `PairShareServerResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pairShareServerResponseDescriptor = $convert.base64Decode(
    'ChdQYWlyU2hhcmVTZXJ2ZXJSZXNwb25zZRIYCgdzdWNjZXNzGAEgASgIUgdzdWNjZXNzEhQKBW'
    'Vycm9yGAIgASgJUgVlcnJvchIyCgZzdGF0dXMYAyABKAsyGi5ibGFkZXdhdGNoLnYxLlNoYXJl'
    'U3RhdHVzUgZzdGF0dXM=');

@$core.Deprecated('Use unpairShareServerRequestDescriptor instead')
const UnpairShareServerRequest$json = {
  '1': 'UnpairShareServerRequest',
};

/// Descriptor for `UnpairShareServerRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List unpairShareServerRequestDescriptor =
    $convert.base64Decode('ChhVbnBhaXJTaGFyZVNlcnZlclJlcXVlc3Q=');

@$core.Deprecated('Use unpairShareServerResponseDescriptor instead')
const UnpairShareServerResponse$json = {
  '1': 'UnpairShareServerResponse',
  '2': [
    {
      '1': 'status',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.bladewatch.v1.ShareStatus',
      '10': 'status'
    },
  ],
};

/// Descriptor for `UnpairShareServerResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List unpairShareServerResponseDescriptor =
    $convert.base64Decode(
        'ChlVbnBhaXJTaGFyZVNlcnZlclJlc3BvbnNlEjIKBnN0YXR1cxgBIAEoCzIaLmJsYWRld2F0Y2'
        'gudjEuU2hhcmVTdGF0dXNSBnN0YXR1cw==');

@$core.Deprecated('Use startShareRequestDescriptor instead')
const StartShareRequest$json = {
  '1': 'StartShareRequest',
};

/// Descriptor for `StartShareRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List startShareRequestDescriptor =
    $convert.base64Decode('ChFTdGFydFNoYXJlUmVxdWVzdA==');

@$core.Deprecated('Use startShareResponseDescriptor instead')
const StartShareResponse$json = {
  '1': 'StartShareResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '10': 'success'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
    {'1': 'url', '3': 3, '4': 1, '5': 9, '10': 'url'},
    {
      '1': 'status',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.bladewatch.v1.ShareStatus',
      '10': 'status'
    },
  ],
};

/// Descriptor for `StartShareResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List startShareResponseDescriptor = $convert.base64Decode(
    'ChJTdGFydFNoYXJlUmVzcG9uc2USGAoHc3VjY2VzcxgBIAEoCFIHc3VjY2VzcxIUCgVlcnJvch'
    'gCIAEoCVIFZXJyb3ISEAoDdXJsGAMgASgJUgN1cmwSMgoGc3RhdHVzGAQgASgLMhouYmxhZGV3'
    'YXRjaC52MS5TaGFyZVN0YXR1c1IGc3RhdHVz');

@$core.Deprecated('Use stopShareRequestDescriptor instead')
const StopShareRequest$json = {
  '1': 'StopShareRequest',
};

/// Descriptor for `StopShareRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List stopShareRequestDescriptor =
    $convert.base64Decode('ChBTdG9wU2hhcmVSZXF1ZXN0');

@$core.Deprecated('Use stopShareResponseDescriptor instead')
const StopShareResponse$json = {
  '1': 'StopShareResponse',
  '2': [
    {
      '1': 'status',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.bladewatch.v1.ShareStatus',
      '10': 'status'
    },
  ],
};

/// Descriptor for `StopShareResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List stopShareResponseDescriptor = $convert.base64Decode(
    'ChFTdG9wU2hhcmVSZXNwb25zZRIyCgZzdGF0dXMYASABKAsyGi5ibGFkZXdhdGNoLnYxLlNoYX'
    'JlU3RhdHVzUgZzdGF0dXM=');

@$core.Deprecated('Use syncShareRequestDescriptor instead')
const SyncShareRequest$json = {
  '1': 'SyncShareRequest',
};

/// Descriptor for `SyncShareRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List syncShareRequestDescriptor =
    $convert.base64Decode('ChBTeW5jU2hhcmVSZXF1ZXN0');

@$core.Deprecated('Use syncShareResponseDescriptor instead')
const SyncShareResponse$json = {
  '1': 'SyncShareResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '10': 'success'},
    {'1': 'error', '3': 2, '4': 1, '5': 9, '10': 'error'},
    {
      '1': 'status',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.bladewatch.v1.ShareStatus',
      '10': 'status'
    },
  ],
};

/// Descriptor for `SyncShareResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List syncShareResponseDescriptor = $convert.base64Decode(
    'ChFTeW5jU2hhcmVSZXNwb25zZRIYCgdzdWNjZXNzGAEgASgIUgdzdWNjZXNzEhQKBWVycm9yGA'
    'IgASgJUgVlcnJvchIyCgZzdGF0dXMYAyABKAsyGi5ibGFkZXdhdGNoLnYxLlNoYXJlU3RhdHVz'
    'UgZzdGF0dXM=');

const $core.Map<$core.String, $core.dynamic> ShareServiceBase$json = {
  '1': 'ShareService',
  '2': [
    {
      '1': 'GetShareStatus',
      '2': '.bladewatch.v1.GetShareStatusRequest',
      '3': '.bladewatch.v1.GetShareStatusResponse'
    },
    {
      '1': 'PairShareServer',
      '2': '.bladewatch.v1.PairShareServerRequest',
      '3': '.bladewatch.v1.PairShareServerResponse'
    },
    {
      '1': 'UnpairShareServer',
      '2': '.bladewatch.v1.UnpairShareServerRequest',
      '3': '.bladewatch.v1.UnpairShareServerResponse'
    },
    {
      '1': 'StartShare',
      '2': '.bladewatch.v1.StartShareRequest',
      '3': '.bladewatch.v1.StartShareResponse'
    },
    {
      '1': 'StopShare',
      '2': '.bladewatch.v1.StopShareRequest',
      '3': '.bladewatch.v1.StopShareResponse'
    },
    {
      '1': 'SyncShare',
      '2': '.bladewatch.v1.SyncShareRequest',
      '3': '.bladewatch.v1.SyncShareResponse'
    },
  ],
};

@$core.Deprecated('Use shareServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    ShareServiceBase$messageJson = {
  '.bladewatch.v1.GetShareStatusRequest': GetShareStatusRequest$json,
  '.bladewatch.v1.GetShareStatusResponse': GetShareStatusResponse$json,
  '.bladewatch.v1.ShareStatus': ShareStatus$json,
  '.bladewatch.v1.PairShareServerRequest': PairShareServerRequest$json,
  '.bladewatch.v1.PairShareServerResponse': PairShareServerResponse$json,
  '.bladewatch.v1.UnpairShareServerRequest': UnpairShareServerRequest$json,
  '.bladewatch.v1.UnpairShareServerResponse': UnpairShareServerResponse$json,
  '.bladewatch.v1.StartShareRequest': StartShareRequest$json,
  '.bladewatch.v1.StartShareResponse': StartShareResponse$json,
  '.bladewatch.v1.StopShareRequest': StopShareRequest$json,
  '.bladewatch.v1.StopShareResponse': StopShareResponse$json,
  '.bladewatch.v1.SyncShareRequest': SyncShareRequest$json,
  '.bladewatch.v1.SyncShareResponse': SyncShareResponse$json,
};

/// Descriptor for `ShareService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List shareServiceDescriptor = $convert.base64Decode(
    'CgxTaGFyZVNlcnZpY2USXQoOR2V0U2hhcmVTdGF0dXMSJC5ibGFkZXdhdGNoLnYxLkdldFNoYX'
    'JlU3RhdHVzUmVxdWVzdBolLmJsYWRld2F0Y2gudjEuR2V0U2hhcmVTdGF0dXNSZXNwb25zZRJg'
    'Cg9QYWlyU2hhcmVTZXJ2ZXISJS5ibGFkZXdhdGNoLnYxLlBhaXJTaGFyZVNlcnZlclJlcXVlc3'
    'QaJi5ibGFkZXdhdGNoLnYxLlBhaXJTaGFyZVNlcnZlclJlc3BvbnNlEmYKEVVucGFpclNoYXJl'
    'U2VydmVyEicuYmxhZGV3YXRjaC52MS5VbnBhaXJTaGFyZVNlcnZlclJlcXVlc3QaKC5ibGFkZX'
    'dhdGNoLnYxLlVucGFpclNoYXJlU2VydmVyUmVzcG9uc2USUQoKU3RhcnRTaGFyZRIgLmJsYWRl'
    'd2F0Y2gudjEuU3RhcnRTaGFyZVJlcXVlc3QaIS5ibGFkZXdhdGNoLnYxLlN0YXJ0U2hhcmVSZX'
    'Nwb25zZRJOCglTdG9wU2hhcmUSHy5ibGFkZXdhdGNoLnYxLlN0b3BTaGFyZVJlcXVlc3QaIC5i'
    'bGFkZXdhdGNoLnYxLlN0b3BTaGFyZVJlc3BvbnNlEk4KCVN5bmNTaGFyZRIfLmJsYWRld2F0Y2'
    'gudjEuU3luY1NoYXJlUmVxdWVzdBogLmJsYWRld2F0Y2gudjEuU3luY1NoYXJlUmVzcG9uc2U=');
