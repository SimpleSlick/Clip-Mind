import 'dart:async';
import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:flutter/services.dart';

typedef _GetForegroundWindowC = IntPtr Function();
typedef _GetWindowTextWC = Int32 Function(IntPtr, Pointer<Utf16>, Int32);
typedef _GetWindowThreadProcessIdC = Uint32 Function(IntPtr, Pointer<Uint32>);
typedef _OpenProcessC = IntPtr Function(Uint32, Int32, Uint32);
typedef _QueryFullProcessImageNameWC = Int32 Function(
  IntPtr,
  Uint32,
  Pointer<Utf16>,
  Pointer<Uint32>,
);
typedef _CloseHandleC = Int32 Function(IntPtr);

class CapturedClip {
  final String text;
  final String? sourceApp;
  final String? sourceTitle;
  const CapturedClip(this.text, this.sourceApp, this.sourceTitle);
}

class ClipboardWatcher {
  final void Function(CapturedClip) onCapture;
  ClipboardWatcher({required this.onCapture});

  Timer? _timer;
  String? _lastText;
  bool _busy = false;

  static final _user32 = DynamicLibrary.open('user32.dll');
  static final _kernel32 = DynamicLibrary.open('kernel32.dll');

  static final _getForegroundWindow = _user32
      .lookupFunction<_GetForegroundWindowC, int Function()>(
        'GetForegroundWindow',
      );
  static final _getWindowText = _user32
      .lookupFunction<_GetWindowTextWC, int Function(int, Pointer<Utf16>, int)>(
        'GetWindowTextW',
      );
  static final _getWindowThreadProcessId = _user32
      .lookupFunction<
        _GetWindowThreadProcessIdC,
        int Function(int, Pointer<Uint32>)
      >('GetWindowThreadProcessId');
  static final _openProcess = _kernel32
      .lookupFunction<_OpenProcessC, int Function(int, int, int)>(
        'OpenProcess',
      );
  static final _queryImageName = _kernel32
      .lookupFunction<
        _QueryFullProcessImageNameWC,
        int Function(int, int, Pointer<Utf16>, Pointer<Uint32>)
      >('QueryFullProcessImageNameW');
  static final _closeHandle = _kernel32
      .lookupFunction<_CloseHandleC, int Function(int)>('CloseHandle');

  Future<void> start() async {
    // seed: whatever already on clipboard at launch is not a new copy
    _lastText = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    _timer = Timer.periodic(const Duration(milliseconds: 400), (_) => _check());
  }

  void stop() => _timer?.cancel();

  Future<void> _check() async {
    if (_busy) return;
    _busy = true;
    try {
      final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
      if (text == null || text.isEmpty || text == _lastText) return;
      _lastText = text;

      final (app, title) = _foregroundSource();
      if (app == 'ClipMind') return; // own copies, avoid loop
      onCapture(CapturedClip(text, app, title));
    } finally {
      _busy = false;
    }
  }

  (String?, String?) _foregroundSource() {
    final hwnd = _getForegroundWindow();
    if (hwnd == 0) return (null, null);

    final titleBuf = calloc<Uint16>(512).cast<Utf16>();
    final pidBuf = calloc<Uint32>();
    try {
      final len = _getWindowText(hwnd, titleBuf, 512);
      final title = len > 0 ? titleBuf.toDartString() : null;

      _getWindowThreadProcessId(hwnd, pidBuf);
      // 0x1000 = PROCESS_QUERY_LIMITED_INFORMATION
      final handle = _openProcess(0x1000, 0, pidBuf.value);
      if (handle == 0) return (null, title);

      final pathBuf = calloc<Uint16>(512).cast<Utf16>();
      final sizeBuf = calloc<Uint32>()..value = 512;
      try {
        final ok = _queryImageName(handle, 0, pathBuf, sizeBuf);
        if (ok == 0) return (null, title);
        final exe = pathBuf.toDartString().split(r'\').last;
        return (_prettyAppName(exe), title);
      } finally {
        calloc.free(pathBuf);
        calloc.free(sizeBuf);
        _closeHandle(handle);
      }
    } finally {
      calloc.free(titleBuf);
      calloc.free(pidBuf);
    }
  }

  String _prettyAppName(String exe) {
    const map = {
      'chrome.exe': 'Chrome',
      'msedge.exe': 'Microsoft Edge',
      'firefox.exe': 'Mozilla FireFox',
      'brave.exe': 'Brave',
      'Opera.exe': 'Opera',
      'Code.exe': 'Visual Studio Code',
      'notepad.exe': 'Notepad',
      'explorer.exe': 'File Explorer',
      'clipmind.exe': 'ClipMind',
    };
    return map[exe] ?? exe.replaceAll('.exe', '');
  }
}
