import 'dart:math';
import 'package:sensors_plus/sensors_plus.dart';

class DeviceOrientationService {
  double? _ax, _ay, _az;
  double? _mx, _my, _mz;

  void start(void Function(double heading) onUpdate) {
    accelerometerEvents.listen((a) {
      _ax = a.x;
      _ay = a.y;
      _az = a.z;
      _compute(onUpdate);
    });

    magnetometerEvents.listen((m) {
      _mx = m.x;
      _my = m.y;
      _mz = m.z;
      _compute(onUpdate);
    });
  }

  void _compute(void Function(double) onUpdate) {
    if (_ax == null || _mx == null) return;

    final pitch = atan2(-_ax!, sqrt(_ay! * _ay! + _az! * _az!));
    final roll = atan2(_ay!, _az!);

    final xh = _mx! * cos(pitch) + _mz! * sin(pitch);
    final yh = _mx! * sin(roll) * sin(pitch) +
        _my! * cos(roll) -
        _mz! * sin(roll) * cos(pitch);

    final azimuth =
        (atan2(yh, xh) * 180 / pi + 360) % 360;

    onUpdate(azimuth);
  }
}
