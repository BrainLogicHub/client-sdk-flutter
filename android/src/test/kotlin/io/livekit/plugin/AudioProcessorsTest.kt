/*
 * Copyright 2024 LiveKit, Inc.
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

package io.livekit.plugin

import org.webrtc.AudioTrackSink
import kotlin.test.Test
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class AudioProcessorsTest {

  @Test
  fun `a track whose id can be read is not disposed`() {
    assertFalse(AudioProcessors(FakeTrack { "TR_agent" }).isTrackDisposed)
  }

  @Test
  fun `a track that throws on reading its id is disposed`() {
    val track = FakeTrack { throw IllegalStateException("MediaStreamTrack has been disposed.") }
    assertTrue(AudioProcessors(track).isTrackDisposed)
  }

  private class FakeTrack(private val readId: () -> String) : LKAudioTrack {
    override fun addSink(sink: AudioTrackSink?) = Unit

    override fun removeSink(sink: AudioTrackSink) = Unit

    override fun id(): String = readId()
  }
}
