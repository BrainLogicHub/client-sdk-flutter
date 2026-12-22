// Copyright 2024 LiveKit, Inc.
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

import 'package:flutter/services.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' as rtc;

import 'package:livekit_client/src/track/audio_visualizer.dart';
import 'package:livekit_client/src/track/audio_visualizer_native.dart';
import 'package:livekit_client/src/track/local/local.dart';

class _FakeMediaStreamTrack extends Fake implements rtc.MediaStreamTrack {
  @override
  String get id => 'TR_agent';
}

class _FakeAudioTrack extends Fake implements AudioTrack {
  @override
  final rtc.MediaStreamTrack mediaStreamTrack = _FakeMediaStreamTrack();
}

void main() {
  final messenger = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const pluginChannel = MethodChannel('livekit_client');
  late AudioVisualizerNative visualizer;
  late List<String> streamCalls;

  void mockPlugin(Future<Object?>? Function(MethodCall call) onStart) {
    messenger.setMockMethodCallHandler(
      pluginChannel,
      (call) => call.method == 'startVisualizer' ? onStart(call) : null,
    );
  }

  setUp(() {
    visualizer = AudioVisualizerNative(_FakeAudioTrack(), visualizerOptions: const AudioVisualizerOptions());
    streamCalls = [];
    messenger.setMockMethodCallHandler(
      MethodChannel('io.livekit.audio.visualizer/eventChannel-TR_agent-${visualizer.visualizerId}'),
      (call) async => streamCalls.add(call.method),
    );
  });

  tearDown(() => messenger.setMockMethodCallHandler(pluginChannel, null));

  test('subscribes once the native visualizer has started', () async {
    mockPlugin((_) async => true);

    await visualizer.start();
    await visualizer.stop();

    expect(streamCalls, ['listen', 'cancel']);
  });

  test('throws without subscribing when the native visualizer fails to start', () async {
    mockPlugin((_) async => throw PlatformException(code: 'error', message: 'MediaStreamTrack has been disposed.'));

    await expectLater(visualizer.start(), throwsStateError);
    await visualizer.stop();

    expect(streamCalls, isEmpty);
  });
}
