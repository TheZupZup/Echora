package com.ryanheise.just_audio;

import android.content.Context;
import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.embedding.engine.FlutterEngine.EngineLifecycleListener;
import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;
import io.flutter.plugin.common.MethodChannel.MethodCallHandler;
import io.flutter.plugin.common.MethodChannel.Result;
import java.util.HashMap;
import java.util.Map;

/**
 * JustAudioPlugin
 */
public class JustAudioPlugin implements FlutterPlugin {
    // Linthra patch: the format of the audio the player is working on, for the
    // "show audio quality" line. What went into the decoder and what the
    // AudioTrack was opened with: numbers and a MIME type only, nothing about
    // the media or its location. It lives here, not on AudioPlayer, so the app
    // can read it without Media3 types on its own classpath (AudioPlayer's
    // supertypes are Media3 interfaces). Static because the app only ever has
    // the one player.
    private static final Object audioFormatLock = new Object();
    private static final Map<String, Object> audioFormat = new HashMap<>();

    static void clearAudioFormat() {
        synchronized (audioFormatLock) {
            audioFormat.clear();
        }
    }

    static void putAudioFormat(String key, @Nullable Object value) {
        // Format.NO_VALUE (-1) and C.RATE_UNSET_INT mean "not stated".
        if (value == null || (value instanceof Integer && (Integer) value <= 0)) {
            return;
        }
        synchronized (audioFormatLock) {
            audioFormat.put(key, value);
        }
    }

    public static Map<String, Object> audioFormatSnapshot() {
        synchronized (audioFormatLock) {
            return new HashMap<>(audioFormat);
        }
    }

    private MethodChannel channel;
    private MainMethodCallHandler methodCallHandler;

    @Override
    public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
        Context applicationContext = binding.getApplicationContext();
        BinaryMessenger messenger = binding.getBinaryMessenger();
        methodCallHandler = new MainMethodCallHandler(applicationContext, messenger);

        channel = new MethodChannel(messenger, "com.ryanheise.just_audio.methods");
        channel.setMethodCallHandler(methodCallHandler);
        @SuppressWarnings("deprecation")
        FlutterEngine engine = binding.getFlutterEngine();
        engine.addEngineLifecycleListener(new EngineLifecycleListener() {
            @Override
            public void onPreEngineRestart() {
                methodCallHandler.dispose();
            }

            @Override
            public void onEngineWillDestroy() {
            }
        });
    }

    @Override
    public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
        methodCallHandler.dispose();
        methodCallHandler = null;

        channel.setMethodCallHandler(null);
    }
}
