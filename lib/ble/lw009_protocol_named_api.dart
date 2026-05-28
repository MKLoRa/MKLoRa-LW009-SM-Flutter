import 'lw009_ble_client.dart';
import 'lw009_param_key.dart';
import 'lw009_protocol_api.dart';

extension Lw009ProtocolNamedReadApi on Lw009ProtocolApi {
  Future<Lw009ParamResult> readManufacturer() => readParam(Lw009ParamKey.manufacturer);
  Future<Lw009ParamResult> readDemandVersion() => readParam(Lw009ParamKey.demandVersion);
  Future<Lw009ParamResult> readChipMac() => readParam(Lw009ParamKey.chipMac);
  Future<Lw009ParamResult> readTimeZone() => readParam(Lw009ParamKey.timeZone);
  Future<Lw009ParamResult> readHeartbeatInterval() => readParam(Lw009ParamKey.heartbeatInterval);
  Future<Lw009ParamResult> readShutdownPayloadEnable() => readParam(Lw009ParamKey.shutdownPayloadEnable);
  Future<Lw009ParamResult> readBatteryPower() => readParam(Lw009ParamKey.batteryPower);
  Future<Lw009ParamResult> readPcbaStatus() => readParam(Lw009ParamKey.pcbaStatus);
  Future<Lw009ParamResult> readSelftestStatus() => readParam(Lw009ParamKey.selftestStatus);
  Future<Lw009ParamResult> readBatteryInfoAll() => readParam(Lw009ParamKey.batteryInfoAll);
  Future<Lw009ParamResult> readLowPowerPayloadEnable() => readParam(Lw009ParamKey.lowPowerPayloadEnable);
  Future<Lw009ParamResult> readPasswordVerifyEnable() => readParam(Lw009ParamKey.passwordVerifyEnable);
  Future<Lw009ParamResult> readPassword() => readParam(Lw009ParamKey.password);
  Future<Lw009ParamResult> readAdvTimeout() => readParam(Lw009ParamKey.advTimeout);
  Future<Lw009ParamResult> readAdvInterval() => readParam(Lw009ParamKey.advInterval);
  Future<Lw009ParamResult> readAdvTxPower() => readParam(Lw009ParamKey.advTxPower);
  Future<Lw009ParamResult> readAdvName() => readParam(Lw009ParamKey.advName);
  Future<Lw009ParamResult> readParkingDetectionPayloadType() =>
      readParam(Lw009ParamKey.parkingDetectionPayloadType);
  Future<Lw009ParamResult> readBleScanTime() => readParam(Lw009ParamKey.bleScanTime);
  Future<Lw009ParamResult> readPayloadBeaconCount() => readParam(Lw009ParamKey.payloadBeaconCount);
  Future<Lw009ParamResult> readNoParkingCalibrationStatus() =>
      readParam(Lw009ParamKey.noParkingCalibrationStatus);
  Future<Lw009ParamResult> readSlaveVersion() => readParam(Lw009ParamKey.slaveVersion);
  Future<Lw009ParamResult> readSlaveWorkMode() => readParam(Lw009ParamKey.slaveWorkMode);
  Future<Lw009ParamResult> readParkingDetectionSensitivity() =>
      readParam(Lw009ParamKey.parkingDetectionSensitivity);
  Future<Lw009ParamResult> readParkingDetectionMode() =>
      readParam(Lw009ParamKey.parkingDetectionMode);
  Future<Lw009ParamResult> readParkingDetectionDuration() =>
      readParam(Lw009ParamKey.parkingDetectionDuration);
  Future<Lw009ParamResult> readParkingDetectionConfirmDuration() =>
      readParam(Lw009ParamKey.parkingDetectionConfirmDuration);
  Future<Lw009ParamResult> readParkingDetectionThreshold() =>
      readParam(Lw009ParamKey.parkingDetectionThreshold);
  Future<Lw009ParamResult> readParkingLotType() => readParam(Lw009ParamKey.parkingLotType);
  Future<Lw009ParamResult> readAutoCalibrationSwitch() =>
      readParam(Lw009ParamKey.autoCalibrationSwitch);
  Future<Lw009ParamResult> readAutoCalibrationThreshold() =>
      readParam(Lw009ParamKey.autoCalibrationThreshold);
  Future<Lw009ParamResult> readAutoCalibrationDelaySampleTime() =>
      readParam(Lw009ParamKey.autoCalibrationDelaySampleTime);
  Future<Lw009ParamResult> readRadarDelayCloseSwitch() =>
      readParam(Lw009ParamKey.radarDelayCloseSwitch);
  Future<Lw009ParamResult> readSlaveLogSwitch() => readParam(Lw009ParamKey.slaveLogSwitch);
  Future<Lw009ParamResult> readFilterPhy() => readParam(Lw009ParamKey.filterPhy);
  Future<Lw009ParamResult> readFilterRssi() => readParam(Lw009ParamKey.filterRssi);
  Future<Lw009ParamResult> readFilterRelationship() => readParam(Lw009ParamKey.filterRelationship);
  Future<Lw009ParamResult> readFilterRawData() => readParam(Lw009ParamKey.filterRawData);
  Future<Lw009ParamResult> readFilterMacPrecise() => readParam(Lw009ParamKey.filterMacPrecise);
  Future<Lw009ParamResult> readFilterMacReverse() => readParam(Lw009ParamKey.filterMacReverse);
  Future<Lw009ParamResult> readFilterMacRules() => readParam(Lw009ParamKey.filterMacRules);
  Future<Lw009ParamResult> readFilterNamePrecise() => readParam(Lw009ParamKey.filterNamePrecise);
  Future<Lw009ParamResult> readFilterNameReverse() => readParam(Lw009ParamKey.filterNameReverse);
  Future<Lw009ParamResult> readFilterNameRules() =>
      readParam(Lw009ParamKey.filterNameRules, packet: true);
  Future<Lw009ParamResult> readFilterIbeaconEnable() => readParam(Lw009ParamKey.filterIbeaconEnable);
  Future<Lw009ParamResult> readFilterIbeaconMajorRange() =>
      readParam(Lw009ParamKey.filterIbeaconMajorRange);
  Future<Lw009ParamResult> readFilterIbeaconMinorRange() =>
      readParam(Lw009ParamKey.filterIbeaconMinorRange);
  Future<Lw009ParamResult> readFilterIbeaconUuid() => readParam(Lw009ParamKey.filterIbeaconUuid);
  Future<Lw009ParamResult> readFilterEddystoneUidEnable() =>
      readParam(Lw009ParamKey.filterEddystoneUidEnable);
  Future<Lw009ParamResult> readFilterEddystoneUidNamespace() =>
      readParam(Lw009ParamKey.filterEddystoneUidNamespace);
  Future<Lw009ParamResult> readFilterEddystoneUidInstance() =>
      readParam(Lw009ParamKey.filterEddystoneUidInstance);
  Future<Lw009ParamResult> readFilterEddystoneUrlEnable() =>
      readParam(Lw009ParamKey.filterEddystoneUrlEnable);
  Future<Lw009ParamResult> readFilterEddystoneUrl() => readParam(Lw009ParamKey.filterEddystoneUrl);
  Future<Lw009ParamResult> readFilterEddystoneTlmEnable() =>
      readParam(Lw009ParamKey.filterEddystoneTlmEnable);
  Future<Lw009ParamResult> readFilterEddystoneTlmVersion() =>
      readParam(Lw009ParamKey.filterEddystoneTlmVersion);
  Future<Lw009ParamResult> readFilterBxpIbeaconEnable() =>
      readParam(Lw009ParamKey.filterBxpIbeaconEnable);
  Future<Lw009ParamResult> readFilterBxpIbeaconMajorRange() =>
      readParam(Lw009ParamKey.filterBxpIbeaconMajorRange);
  Future<Lw009ParamResult> readFilterBxpIbeaconMinorRange() =>
      readParam(Lw009ParamKey.filterBxpIbeaconMinorRange);
  Future<Lw009ParamResult> readFilterBxpIbeaconUuid() =>
      readParam(Lw009ParamKey.filterBxpIbeaconUuid);
  Future<Lw009ParamResult> readFilterBxpAcc() => readParam(Lw009ParamKey.filterBxpAcc);
  Future<Lw009ParamResult> readFilterBxpTh() => readParam(Lw009ParamKey.filterBxpTh);
  Future<Lw009ParamResult> readFilterBxpDevice() => readParam(Lw009ParamKey.filterBxpDevice);
  Future<Lw009ParamResult> readFilterBxpButtonEnable() =>
      readParam(Lw009ParamKey.filterBxpButtonEnable);
  Future<Lw009ParamResult> readFilterBxpButtonRules() =>
      readParam(Lw009ParamKey.filterBxpButtonRules);
  Future<Lw009ParamResult> readFilterBxpTagEnable() => readParam(Lw009ParamKey.filterBxpTagEnable);
  Future<Lw009ParamResult> readFilterBxpTagPrecise() => readParam(Lw009ParamKey.filterBxpTagPrecise);
  Future<Lw009ParamResult> readFilterBxpTagReverse() => readParam(Lw009ParamKey.filterBxpTagReverse);
  Future<Lw009ParamResult> readFilterBxpTagRules() => readParam(Lw009ParamKey.filterBxpTagRules);
  Future<Lw009ParamResult> readFilterMkPirEnable() => readParam(Lw009ParamKey.filterMkPirEnable);
  Future<Lw009ParamResult> readFilterMkPirDetectionStatus() =>
      readParam(Lw009ParamKey.filterMkPirDetectionStatus);
  Future<Lw009ParamResult> readFilterMkPirSensorSensitivity() =>
      readParam(Lw009ParamKey.filterMkPirSensorSensitivity);
  Future<Lw009ParamResult> readFilterMkPirDoorStatus() =>
      readParam(Lw009ParamKey.filterMkPirDoorStatus);
  Future<Lw009ParamResult> readFilterMkPirDelayResStatus() =>
      readParam(Lw009ParamKey.filterMkPirDelayResStatus);
  Future<Lw009ParamResult> readFilterMkPirMajor() => readParam(Lw009ParamKey.filterMkPirMajor);
  Future<Lw009ParamResult> readFilterMkPirMinor() => readParam(Lw009ParamKey.filterMkPirMinor);
  Future<Lw009ParamResult> readFilterOtherEnable() => readParam(Lw009ParamKey.filterOtherEnable);
  Future<Lw009ParamResult> readFilterOtherRelationship() =>
      readParam(Lw009ParamKey.filterOtherRelationship);
  Future<Lw009ParamResult> readFilterOtherRules() => readParam(Lw009ParamKey.filterOtherRules);
  Future<Lw009ParamResult> readLoraNetworkStatus() => readParam(Lw009ParamKey.loraNetworkStatus);
  Future<Lw009ParamResult> readLoraRegion() => readParam(Lw009ParamKey.loraRegion);
  Future<Lw009ParamResult> readLoraMode() => readParam(Lw009ParamKey.loraMode);
  Future<Lw009ParamResult> readLoraDevEui() => readParam(Lw009ParamKey.loraDevEui);
  Future<Lw009ParamResult> readLoraAppEui() => readParam(Lw009ParamKey.loraAppEui);
  Future<Lw009ParamResult> readLoraAppKey() => readParam(Lw009ParamKey.loraAppKey);
  Future<Lw009ParamResult> readLoraDevAddr() => readParam(Lw009ParamKey.loraDevAddr);
  Future<Lw009ParamResult> readLoraAppSkey() => readParam(Lw009ParamKey.loraAppSkey);
  Future<Lw009ParamResult> readLoraNwkSkey() => readParam(Lw009ParamKey.loraNwkSkey);
  Future<Lw009ParamResult> readLoraAdrAckLimit() => readParam(Lw009ParamKey.loraAdrAckLimit);
  Future<Lw009ParamResult> readLoraAdrAckDelay() => readParam(Lw009ParamKey.loraAdrAckDelay);
  Future<Lw009ParamResult> readLoraCh() => readParam(Lw009ParamKey.loraCh);
  Future<Lw009ParamResult> readLoraDr() => readParam(Lw009ParamKey.loraDr);
  Future<Lw009ParamResult> readLoraUplinkStrategy() => readParam(Lw009ParamKey.loraUplinkStrategy);
  Future<Lw009ParamResult> readLoraDutycycle() => readParam(Lw009ParamKey.loraDutycycle);
  Future<Lw009ParamResult> readLoraTimeSyncInterval() =>
      readParam(Lw009ParamKey.loraTimeSyncInterval);
  Future<Lw009ParamResult> readLoraNetworkCheckInterval() =>
      readParam(Lw009ParamKey.loraNetworkCheckInterval);
  Future<Lw009ParamResult> readHeartbeatPayload() => readParam(Lw009ParamKey.heartbeatPayload);
  Future<Lw009ParamResult> readParkingInfoPayload() => readParam(Lw009ParamKey.parkingInfoPayload);
  Future<Lw009ParamResult> readBeaconPayload() => readParam(Lw009ParamKey.beaconPayload);
  Future<Lw009ParamResult> readLowPowerPayload() => readParam(Lw009ParamKey.lowPowerPayload);
  Future<Lw009ParamResult> readShutdownPayload() => readParam(Lw009ParamKey.shutdownPayload);
  Future<Lw009ParamResult> readEventPayload() => readParam(Lw009ParamKey.eventPayload);
}

extension Lw009ProtocolNamedWriteApi on Lw009ProtocolApi {
  Future<bool> writeCloseEmpty() => writeParam(Lw009ParamKey.close, const []);
  Future<bool> writeRebootEmpty() => writeParam(Lw009ParamKey.reboot, const []);
  Future<bool> writeResetEmpty() => writeParam(Lw009ParamKey.reset, const []);
  Future<bool> writeManufacturer(List<int> data) => writeParam(Lw009ParamKey.manufacturer, data);
  Future<bool> writeTimeZone(List<int> data) => writeParam(Lw009ParamKey.timeZone, data);
  Future<bool> writeHeartbeatInterval(List<int> data) =>
      writeParam(Lw009ParamKey.heartbeatInterval, data);
  Future<bool> writeShutdownPayloadEnable(List<int> data) =>
      writeParam(Lw009ParamKey.shutdownPayloadEnable, data);
  Future<bool> writeLowPowerPayloadEnable(List<int> data) =>
      writeParam(Lw009ParamKey.lowPowerPayloadEnable, data);
  Future<bool> writePasswordVerifyEnable(List<int> data) =>
      writeParam(Lw009ParamKey.passwordVerifyEnable, data);
  Future<bool> writePassword(List<int> data) => writeParam(Lw009ParamKey.password, data);
  Future<bool> writeAdvTimeout(List<int> data) => writeParam(Lw009ParamKey.advTimeout, data);
  Future<bool> writeAdvInterval(List<int> data) => writeParam(Lw009ParamKey.advInterval, data);
  Future<bool> writeAdvTxPower(List<int> data) => writeParam(Lw009ParamKey.advTxPower, data);
  Future<bool> writeAdvName(List<int> data) => writeParam(Lw009ParamKey.advName, data);
  Future<bool> writeNoParkingCalibrationEmpty() =>
      writeParam(Lw009ParamKey.noParkingCalibration, const []);
  Future<bool> writeTriggerParkingDetectionEmpty() =>
      writeParam(Lw009ParamKey.triggerParkingDetection, const []);
  Future<bool> writeTriggerSlaveResetEmpty() =>
      writeParam(Lw009ParamKey.triggerSlaveReset, const []);
  Future<bool> writeTriggerParkingDetectionTimesEmpty() =>
      writeParam(Lw009ParamKey.triggerParkingDetectionTimes, const []);
  Future<bool> writeParkingDetectionSensitivity(List<int> data) =>
      writeParam(Lw009ParamKey.parkingDetectionSensitivity, data);
  Future<bool> writeParkingDetectionMode(List<int> data) =>
      writeParam(Lw009ParamKey.parkingDetectionMode, data);
  Future<bool> writeParkingDetectionDuration(List<int> data) =>
      writeParam(Lw009ParamKey.parkingDetectionDuration, data);
  Future<bool> writeParkingDetectionConfirmDuration(List<int> data) =>
      writeParam(Lw009ParamKey.parkingDetectionConfirmDuration, data);
  Future<bool> writeParkingDetectionThreshold(List<int> data) =>
      writeParam(Lw009ParamKey.parkingDetectionThreshold, data);
  Future<bool> writeParkingLotType(List<int> data) =>
      writeParam(Lw009ParamKey.parkingLotType, data);
  Future<bool> writeAutoCalibrationSwitch(List<int> data) =>
      writeParam(Lw009ParamKey.autoCalibrationSwitch, data);
  Future<bool> writeAutoCalibrationThreshold(List<int> data) =>
      writeParam(Lw009ParamKey.autoCalibrationThreshold, data);
  Future<bool> writeAutoCalibrationDelaySampleTime(List<int> data) =>
      writeParam(Lw009ParamKey.autoCalibrationDelaySampleTime, data);
  Future<bool> writeRadarDelayCloseSwitch(List<int> data) =>
      writeParam(Lw009ParamKey.radarDelayCloseSwitch, data);
  Future<bool> writeSlaveLogSwitch(List<int> data) =>
      writeParam(Lw009ParamKey.slaveLogSwitch, data);
  Future<bool> writeParkingDetectionPayloadType(List<int> data) =>
      writeParam(Lw009ParamKey.parkingDetectionPayloadType, data);
  Future<bool> writeBleScanTime(List<int> data) => writeParam(Lw009ParamKey.bleScanTime, data);
  Future<bool> writePayloadBeaconCount(List<int> data) =>
      writeParam(Lw009ParamKey.payloadBeaconCount, data);
  Future<bool> writeFilterPhy(List<int> data) => writeParam(Lw009ParamKey.filterPhy, data);
  Future<bool> writeFilterRssi(List<int> data) => writeParam(Lw009ParamKey.filterRssi, data);
  Future<bool> writeFilterRelationship(List<int> data) =>
      writeParam(Lw009ParamKey.filterRelationship, data);
  Future<bool> writeFilterRawData(List<int> data) => writeParam(Lw009ParamKey.filterRawData, data);
  Future<bool> writeFilterMacPrecise(List<int> data) =>
      writeParam(Lw009ParamKey.filterMacPrecise, data);
  Future<bool> writeFilterMacReverse(List<int> data) =>
      writeParam(Lw009ParamKey.filterMacReverse, data);
  Future<bool> writeFilterMacRules(List<int> data) =>
      writeParam(Lw009ParamKey.filterMacRules, data);
  Future<bool> writeFilterNamePrecise(List<int> data) =>
      writeParam(Lw009ParamKey.filterNamePrecise, data);
  Future<bool> writeFilterNameReverse(List<int> data) =>
      writeParam(Lw009ParamKey.filterNameReverse, data);
  Future<bool> writeFilterNameRules(List<int> data) =>
      writeParam(Lw009ParamKey.filterNameRules, data, packet: data.isNotEmpty);
  Future<bool> writeFilterIbeaconEnable(List<int> data) =>
      writeParam(Lw009ParamKey.filterIbeaconEnable, data);
  Future<bool> writeFilterIbeaconMajorRange(List<int> data) =>
      writeParam(Lw009ParamKey.filterIbeaconMajorRange, data);
  Future<bool> writeFilterIbeaconMinorRange(List<int> data) =>
      writeParam(Lw009ParamKey.filterIbeaconMinorRange, data);
  Future<bool> writeFilterIbeaconUuid(List<int> data) =>
      writeParam(Lw009ParamKey.filterIbeaconUuid, data);
  Future<bool> writeFilterEddystoneUidEnable(List<int> data) =>
      writeParam(Lw009ParamKey.filterEddystoneUidEnable, data);
  Future<bool> writeFilterEddystoneUidNamespace(List<int> data) =>
      writeParam(Lw009ParamKey.filterEddystoneUidNamespace, data);
  Future<bool> writeFilterEddystoneUidInstance(List<int> data) =>
      writeParam(Lw009ParamKey.filterEddystoneUidInstance, data);
  Future<bool> writeFilterEddystoneUrlEnable(List<int> data) =>
      writeParam(Lw009ParamKey.filterEddystoneUrlEnable, data);
  Future<bool> writeFilterEddystoneUrl(List<int> data) =>
      writeParam(Lw009ParamKey.filterEddystoneUrl, data);
  Future<bool> writeFilterEddystoneTlmEnable(List<int> data) =>
      writeParam(Lw009ParamKey.filterEddystoneTlmEnable, data);
  Future<bool> writeFilterEddystoneTlmVersion(List<int> data) =>
      writeParam(Lw009ParamKey.filterEddystoneTlmVersion, data);
  Future<bool> writeFilterBxpIbeaconEnable(List<int> data) =>
      writeParam(Lw009ParamKey.filterBxpIbeaconEnable, data);
  Future<bool> writeFilterBxpIbeaconMajorRange(List<int> data) =>
      writeParam(Lw009ParamKey.filterBxpIbeaconMajorRange, data);
  Future<bool> writeFilterBxpIbeaconMinorRange(List<int> data) =>
      writeParam(Lw009ParamKey.filterBxpIbeaconMinorRange, data);
  Future<bool> writeFilterBxpIbeaconUuid(List<int> data) =>
      writeParam(Lw009ParamKey.filterBxpIbeaconUuid, data);
  Future<bool> writeFilterBxpAcc(List<int> data) => writeParam(Lw009ParamKey.filterBxpAcc, data);
  Future<bool> writeFilterBxpTh(List<int> data) => writeParam(Lw009ParamKey.filterBxpTh, data);
  Future<bool> writeFilterBxpDevice(List<int> data) =>
      writeParam(Lw009ParamKey.filterBxpDevice, data);
  Future<bool> writeFilterBxpButtonEnable(List<int> data) =>
      writeParam(Lw009ParamKey.filterBxpButtonEnable, data);
  Future<bool> writeFilterBxpButtonRules(List<int> data) =>
      writeParam(Lw009ParamKey.filterBxpButtonRules, data);
  Future<bool> writeFilterBxpTagEnable(List<int> data) =>
      writeParam(Lw009ParamKey.filterBxpTagEnable, data);
  Future<bool> writeFilterBxpTagPrecise(List<int> data) =>
      writeParam(Lw009ParamKey.filterBxpTagPrecise, data);
  Future<bool> writeFilterBxpTagReverse(List<int> data) =>
      writeParam(Lw009ParamKey.filterBxpTagReverse, data);
  Future<bool> writeFilterBxpTagRules(List<int> data) =>
      writeParam(Lw009ParamKey.filterBxpTagRules, data);
  Future<bool> writeFilterMkPirEnable(List<int> data) =>
      writeParam(Lw009ParamKey.filterMkPirEnable, data);
  Future<bool> writeFilterMkPirDetectionStatus(List<int> data) =>
      writeParam(Lw009ParamKey.filterMkPirDetectionStatus, data);
  Future<bool> writeFilterMkPirSensorSensitivity(List<int> data) =>
      writeParam(Lw009ParamKey.filterMkPirSensorSensitivity, data);
  Future<bool> writeFilterMkPirDoorStatus(List<int> data) =>
      writeParam(Lw009ParamKey.filterMkPirDoorStatus, data);
  Future<bool> writeFilterMkPirDelayResStatus(List<int> data) =>
      writeParam(Lw009ParamKey.filterMkPirDelayResStatus, data);
  Future<bool> writeFilterMkPirMajor(List<int> data) =>
      writeParam(Lw009ParamKey.filterMkPirMajor, data);
  Future<bool> writeFilterMkPirMinor(List<int> data) =>
      writeParam(Lw009ParamKey.filterMkPirMinor, data);
  Future<bool> writeFilterOtherEnable(List<int> data) =>
      writeParam(Lw009ParamKey.filterOtherEnable, data);
  Future<bool> writeFilterOtherRelationship(List<int> data) =>
      writeParam(Lw009ParamKey.filterOtherRelationship, data);
  Future<bool> writeFilterOtherRules(List<int> data) =>
      writeParam(Lw009ParamKey.filterOtherRules, data);
  Future<bool> writeLoraRegion(List<int> data) => writeParam(Lw009ParamKey.loraRegion, data);
  Future<bool> writeLoraMode(List<int> data) => writeParam(Lw009ParamKey.loraMode, data);
  Future<bool> writeLoraDevEui(List<int> data) => writeParam(Lw009ParamKey.loraDevEui, data);
  Future<bool> writeLoraAppEui(List<int> data) => writeParam(Lw009ParamKey.loraAppEui, data);
  Future<bool> writeLoraAppKey(List<int> data) => writeParam(Lw009ParamKey.loraAppKey, data);
  Future<bool> writeLoraDevAddr(List<int> data) => writeParam(Lw009ParamKey.loraDevAddr, data);
  Future<bool> writeLoraAppSkey(List<int> data) => writeParam(Lw009ParamKey.loraAppSkey, data);
  Future<bool> writeLoraNwkSkey(List<int> data) => writeParam(Lw009ParamKey.loraNwkSkey, data);
  Future<bool> writeLoraAdrAckLimit(List<int> data) =>
      writeParam(Lw009ParamKey.loraAdrAckLimit, data);
  Future<bool> writeLoraAdrAckDelay(List<int> data) =>
      writeParam(Lw009ParamKey.loraAdrAckDelay, data);
  Future<bool> writeLoraCh(List<int> data) => writeParam(Lw009ParamKey.loraCh, data);
  Future<bool> writeLoraDr(List<int> data) => writeParam(Lw009ParamKey.loraDr, data);
  Future<bool> writeLoraUplinkStrategy(List<int> data) =>
      writeParam(Lw009ParamKey.loraUplinkStrategy, data);
  Future<bool> writeLoraDutycycle(List<int> data) => writeParam(Lw009ParamKey.loraDutycycle, data);
  Future<bool> writeLoraTimeSyncInterval(List<int> data) =>
      writeParam(Lw009ParamKey.loraTimeSyncInterval, data);
  Future<bool> writeLoraNetworkCheckInterval(List<int> data) =>
      writeParam(Lw009ParamKey.loraNetworkCheckInterval, data);
  Future<bool> writeHeartbeatPayload(List<int> data) =>
      writeParam(Lw009ParamKey.heartbeatPayload, data);
  Future<bool> writeParkingInfoPayload(List<int> data) =>
      writeParam(Lw009ParamKey.parkingInfoPayload, data);
  Future<bool> writeBeaconPayload(List<int> data) => writeParam(Lw009ParamKey.beaconPayload, data);
  Future<bool> writeLowPowerPayload(List<int> data) =>
      writeParam(Lw009ParamKey.lowPowerPayload, data);
  Future<bool> writeShutdownPayload(List<int> data) =>
      writeParam(Lw009ParamKey.shutdownPayload, data);
  Future<bool> writeEventPayload(List<int> data) => writeParam(Lw009ParamKey.eventPayload, data);
}
