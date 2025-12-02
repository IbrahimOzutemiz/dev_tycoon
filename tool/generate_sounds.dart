import 'dart:io';
import 'dart:math';

void main() async {
  final directory = Directory('assets/sounds');
  if (!await directory.exists()) {
    await directory.create(recursive: true);
  }

  // 1. Click Sound (Short high pitch blip)
  await createWavFile(
    'assets/sounds/click.wav',
    durationMs: 50,
    frequency: 800,
    volume: 0.5,
    waveType: 'sine',
  );

  // 2. Success Sound (Rising tone)
  await createRisingTone(
    'assets/sounds/success.wav',
    durationMs: 300,
    startFreq: 400,
    endFreq: 800,
  );

  // 3. Upgrade Sound (Power up effect)
  await createRisingTone(
    'assets/sounds/upgrade.wav',
    durationMs: 400,
    startFreq: 300,
    endFreq: 1000,
    volume: 0.6,
  );

  // 4. Achievement Sound (Fanfare-ish sequence)
  await createSequence('assets/sounds/achievement.wav', [
    Tone(523.25, 100), // C5
    Tone(659.25, 100), // E5
    Tone(783.99, 200), // G5
    Tone(1046.50, 400), // C6
  ]);

  // 5. Error Sound (Low buzz)
  await createWavFile(
    'assets/sounds/error.wav',
    durationMs: 200,
    frequency: 150,
    volume: 0.5,
    waveType: 'square',
  );

  print('All sound files generated successfully in assets/sounds/');
}

class Tone {
  final double freq;
  final int durationMs;
  Tone(this.freq, this.durationMs);
}

Future<void> createSequence(String path, List<Tone> tones) async {
  final sampleRate = 44100;
  final totalDurationMs = tones.fold(0, (sum, t) => sum + t.durationMs);
  final numSamples = (sampleRate * totalDurationMs / 1000).toInt();
  final dataSize = numSamples * 2; // 16-bit samples
  final fileSize = 36 + dataSize;

  final file = File(path);
  final sink = file.openWrite();

  // Write WAV Header
  writeWavHeader(sink, fileSize, sampleRate, dataSize);

  // Write Data
  for (var tone in tones) {
    final toneSamples = (sampleRate * tone.durationMs / 1000).toInt();
    for (int i = 0; i < toneSamples; i++) {
      double t = i / sampleRate;
      double sampleValue = sin(2 * pi * tone.freq * t);

      // Apply envelope (fade in/out) to avoid clicking
      if (i < 500) sampleValue *= (i / 500);
      if (i > toneSamples - 500) sampleValue *= ((toneSamples - i) / 500);

      int sampleInt = (sampleValue * 32767 * 0.5).toInt();
      sink.add([sampleInt & 0xFF, (sampleInt >> 8) & 0xFF]);
    }
  }

  await sink.close();
}

Future<void> createRisingTone(
  String path, {
  required int durationMs,
  required double startFreq,
  required double endFreq,
  double volume = 0.5,
}) async {
  final sampleRate = 44100;
  final numSamples = (sampleRate * durationMs / 1000).toInt();
  final dataSize = numSamples * 2;
  final fileSize = 36 + dataSize;

  final file = File(path);
  final sink = file.openWrite();

  writeWavHeader(sink, fileSize, sampleRate, dataSize);

  for (int i = 0; i < numSamples; i++) {
    double t = i / sampleRate;
    double progress = i / numSamples;
    double currentFreq = startFreq + (endFreq - startFreq) * progress;

    double sampleValue = sin(2 * pi * currentFreq * t);
    int sampleInt = (sampleValue * 32767 * volume).toInt();
    sink.add([sampleInt & 0xFF, (sampleInt >> 8) & 0xFF]);
  }

  await sink.close();
}

Future<void> createWavFile(
  String path, {
  required int durationMs,
  required double frequency,
  double volume = 0.5,
  String waveType = 'sine',
}) async {
  final sampleRate = 44100;
  final numSamples = (sampleRate * durationMs / 1000).toInt();
  final dataSize = numSamples * 2;
  final fileSize = 36 + dataSize;

  final file = File(path);
  final sink = file.openWrite();

  writeWavHeader(sink, fileSize, sampleRate, dataSize);

  for (int i = 0; i < numSamples; i++) {
    double t = i / sampleRate;
    double sampleValue = 0;

    if (waveType == 'sine') {
      sampleValue = sin(2 * pi * frequency * t);
    } else if (waveType == 'square') {
      sampleValue = (sin(2 * pi * frequency * t) > 0) ? 1.0 : -1.0;
    }

    // Simple envelope
    if (i < 500) sampleValue *= (i / 500);
    if (i > numSamples - 500) sampleValue *= ((numSamples - i) / 500);

    int sampleInt = (sampleValue * 32767 * volume).toInt();
    sink.add([sampleInt & 0xFF, (sampleInt >> 8) & 0xFF]);
  }

  await sink.close();
}

void writeWavHeader(IOSink sink, int fileSize, int sampleRate, int dataSize) {
  // RIFF chunk
  sink.addString('RIFF');
  sink.addInt32(fileSize);
  sink.addString('WAVE');

  // fmt chunk
  sink.addString('fmt ');
  sink.addInt32(16); // chunk size
  sink.addInt16(1); // PCM format
  sink.addInt16(1); // channels (mono)
  sink.addInt32(sampleRate);
  sink.addInt32(sampleRate * 2); // byte rate
  sink.addInt16(2); // block align
  sink.addInt16(16); // bits per sample

  // data chunk
  sink.addString('data');
  sink.addInt32(dataSize);
}

extension IOSinkExt on IOSink {
  void addString(String s) => add(s.codeUnits);
  void addInt32(int val) {
    add([
      val & 0xFF,
      (val >> 8) & 0xFF,
      (val >> 16) & 0xFF,
      (val >> 24) & 0xFF,
    ]);
  }

  void addInt16(int val) {
    add([val & 0xFF, (val >> 8) & 0xFF]);
  }
}
