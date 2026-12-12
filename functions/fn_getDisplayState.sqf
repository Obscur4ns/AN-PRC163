params [
    ["_radioId","",[""]]
];

if (_radioId isEqualTo "") then {
    _radioId = [] call UKSF_PRC163_fnc_getTargetRadio;
};

private _pair = [
    toLower _radioId,
    player,
    false
] call UKSF_PRC163_fnc_resolvePair;

_pair params [
    ["_radioA","",[""]],
    ["_radioB","",[""]]
];

if (
    _radioA isEqualTo "" ||
    {_radioB isEqualTo ""}
) exitWith {
    createHashMap
};

private _read = {
    params ["_name","_default"];
    private _value = [
        _radioA,
        "getState",
        _name
    ] call acre_sys_data_fnc_dataEvent;
    if (isNil "_value") then {_default} else {_value}
};

private _normalisePower = {
    params ["_value"];
    if (_value isEqualTo 1 || {_value isEqualTo true}) then {1} else {0}
};

private _getSpatialText = {
    params ["_value"];
    switch (_value) do {
        case -1: {"LEFT"};
        case 1: {"RIGHT"};
        default {"BOTH"};
    }
};

private _getTxPowerText = {
    params ["_power"];
    switch (_power) do {
        case 250: {"0.25 W"};
        case 500: {"0.5 W"};
        case 1000: {"1 W"};
        case 2500: {"2.5 W"};
        case 5000: {"5 W"};
        default {
            if (_power < 0) then {"---"} else {format ["%1 mW",_power]}
        };
    }
};

private _powerAValue = [
    _radioA,
    "getOnOffState"
] call acre_sys_data_fnc_dataEvent;

private _powerBValue = [
    _radioB,
    "getOnOffState"
] call acre_sys_data_fnc_dataEvent;

if (isNil "_powerAValue") then {_powerAValue = 0};
if (isNil "_powerBValue") then {_powerBValue = 0};

private _powerA = [_powerAValue] call _normalisePower;
private _powerB = [_powerBValue] call _normalisePower;

private _power = if (_powerA isEqualTo 1 || {_powerB isEqualTo 1}) then {1} else {0};

private _batteryRecord = [_radioA] call UKSF_PRC163_fnc_getBatteryRecord;
private _physicalSlot = _batteryRecord param [0,-1,[0]];
private _batteryInstalled = _batteryRecord param [1,0,[0]];
private _batterySerial = _batteryRecord param [2,"",[""]];
private _batteryCharge = (_batteryRecord param [3,0,[0]]) max 0 min 1;
private _batteryHealth = (_batteryRecord param [4,1,[0]]) max 0 min 1;

if (_batteryInstalled isEqualTo 0) then {
    _batterySerial = "";
    _batteryCharge = 0;
};

private _lowThreshold = (
    missionNamespace getVariable ["UKSF_PRC163_BatteryLowThreshold",0.1]
) max 0 min 1;

private _criticalThreshold = (
    missionNamespace getVariable ["UKSF_PRC163_BatteryCriticalThreshold",0.05]
) max 0 min _lowThreshold;

private _batteryStatus = if (_batteryInstalled isEqualTo 0) then {
    "NO BATTERY"
} else {
    if (_batteryHealth <= 0) then {
        "UNSERVICEABLE"
    } else {
        if (_batteryCharge <= 0) then {
            "EMPTY"
        } else {
            if (_batteryCharge <= _criticalThreshold) then {
                "CRITICAL"
            } else {
                if (_batteryCharge <= _lowThreshold) then {"LOW"} else {"NORMAL"}
            }
        }
    }
};

private _batteryText = if (_batteryInstalled isEqualTo 0) then {
    "NO BAT"
} else {
    format ["BAT %1%2",round (_batteryCharge * 100),"%"]
};

private _selectedLine = ["prc163SelectedLine",0] call _read;
if !(_selectedLine in [0,1]) then {_selectedLine = 0};

private _channelsA = [_radioA,"getState","channels"] call acre_sys_data_fnc_dataEvent;
private _channelsB = [_radioB,"getState","channels"] call acre_sys_data_fnc_dataEvent;
if !(_channelsA isEqualType []) then {_channelsA = []};
if !(_channelsB isEqualType []) then {_channelsB = []};

private _presetCountA = (count _channelsA) min 99;
private _presetCountB = (count _channelsB) min 99;

private _channelA = ["prc163ChannelA",0] call _read;
private _channelB = ["prc163ChannelB",if (_presetCountB > 1) then {1} else {0}] call _read;

if !(_channelA isEqualType 0 && {_channelA >= 0} && {_channelA < _presetCountA}) then {
    _channelA = [_radioA,"getCurrentChannel"] call acre_sys_data_fnc_dataEvent;
};
if !(_channelB isEqualType 0 && {_channelB >= 0} && {_channelB < _presetCountB}) then {
    _channelB = [_radioB,"getCurrentChannel"] call acre_sys_data_fnc_dataEvent;
};
if !(_channelA isEqualType 0 && {_channelA >= 0}) then {_channelA = 0};
if !(_channelB isEqualType 0 && {_channelB >= 0}) then {_channelB = 0};
_channelA = floor _channelA;
_channelB = floor _channelB;

private _dataA = [_radioA,"getChannelData",_channelA] call acre_sys_data_fnc_dataEvent;
private _dataB = [_radioB,"getChannelData",_channelB] call acre_sys_data_fnc_dataEvent;

private _frequencyA = if (
    !isNil "_dataA" &&
    {_dataA isEqualType locationNull}
) then {
    _dataA getVariable ["frequencyRX",-1]
} else {-1};

private _frequencyB = if (
    !isNil "_dataB" &&
    {_dataB isEqualType locationNull}
) then {
    _dataB getVariable ["frequencyRX",-1]
} else {-1};

private _frequencyAText = if (_frequencyA < 0) then {"---.---"} else {format ["%1",_frequencyA toFixed 3]};
private _frequencyBText = if (_frequencyB < 0) then {"---.---"} else {format ["%1",_frequencyB toFixed 3]};

private _txPowerA = [_radioA,0] call UKSF_PRC163_fnc_getTxPower;
private _txPowerB = [_radioA,1] call UKSF_PRC163_fnc_getTxPower;
private _txPowerAText = [_txPowerA] call _getTxPowerText;
private _txPowerBText = [_txPowerB] call _getTxPowerText;

private _spatialA = ["prc163SpatialA",0] call _read;
private _spatialB = ["prc163SpatialB",0] call _read;
if !(_spatialA in [-1,0,1]) then {_spatialA = 0};
if !(_spatialB in [-1,0,1]) then {_spatialB = 0};

private _volumeA = ["prc163VolumeA",1] call _read;
private _volumeB = ["prc163VolumeB",1] call _read;
if !(_volumeA isEqualType 0) then {_volumeA = 1};
if !(_volumeB isEqualType 0) then {_volumeB = 1};
_volumeA = _volumeA max 0 min 1;
_volumeB = _volumeB max 0 min 1;

/* Native receive scratch is local, cheap and authoritative. */
private _signalA = [_radioA,"receivingSignal",0] call acre_sys_data_fnc_getScratchData;
private _signalB = [_radioB,"receivingSignal",0] call acre_sys_data_fnc_getScratchData;
private _receivingA = if (_signalA isEqualType 0 && {_signalA > 0}) then {1} else {0};
private _receivingB = if (_signalB isEqualType 0 && {_signalB > 0}) then {1} else {0};

private _transmittingA = ["prc163TransmittingA",0] call _read;
private _transmittingB = ["prc163TransmittingB",0] call _read;
private _dualWatch = ["prc163DualWatch",1] call _read;
if !(_dualWatch in [0,1]) then {_dualWatch = 1};

private _pttA = [_radioA,"prc163PTTDown",0] call {
    params ["_id","_name","_default"];
    private _v = [_id,"getState",_name] call acre_sys_data_fnc_dataEvent;
    if (isNil "_v") then {_default} else {_v}
};
private _pttB = [_radioB,"prc163PTTDown",0] call {
    params ["_id","_name","_default"];
    private _v = [_id,"getState",_name] call acre_sys_data_fnc_dataEvent;
    if (isNil "_v") then {_default} else {_v}
};
private _pttDown = if (_pttA isEqualTo 1 || {_pttB isEqualTo 1}) then {1} else {0};

private _selectedChannel = [_channelA,_channelB] select _selectedLine;
private _selectedFrequency = [_frequencyA,_frequencyB] select _selectedLine;
private _selectedFrequencyText = [_frequencyAText,_frequencyBText] select _selectedLine;
private _selectedTxPower = [_txPowerA,_txPowerB] select _selectedLine;
private _selectedTxPowerText = [_txPowerAText,_txPowerBText] select _selectedLine;
private _selectedSpatial = [_spatialA,_spatialB] select _selectedLine;
private _selectedVolume = [_volumeA,_volumeB] select _selectedLine;
private _selectedReceiving = [_receivingA,_receivingB] select _selectedLine;
private _selectedTransmitting = [_transmittingA,_transmittingB] select _selectedLine;

private _state = createHashMapFromArray [
    ["radioId",toLower _radioId],
    ["radioA",_radioA],
    ["radioB",_radioB],
    ["physicalSlot",_physicalSlot],
    ["power",_power],
    ["powerA",_powerA],
    ["powerB",_powerB],
    ["powerText",if (_power isEqualTo 1) then {"ON"} else {"OFF"}],
    ["batteryInstalled",_batteryInstalled],
    ["batterySerial",_batterySerial],
    ["batteryCharge",_batteryCharge],
    ["batteryChargePercent",round (_batteryCharge * 100)],
    ["batteryHealth",_batteryHealth],
    ["batteryHealthPercent",round (_batteryHealth * 100)],
    ["batteryUsable",_batteryInstalled isEqualTo 1 && {_batteryCharge > 0} && {_batteryHealth > 0}],
    ["batteryStatus",_batteryStatus],
    ["batteryText",_batteryText],
    ["selectedLine",_selectedLine],
    ["selectedLineName",["R/T 1","R/T 2"] select _selectedLine],
    ["channelA",_channelA],
    ["channelB",_channelB],
    ["channelADisplay",_channelA + 1],
    ["channelBDisplay",_channelB + 1],
    ["presetCountA",_presetCountA],
    ["presetCountB",_presetCountB],
    ["frequencyA",_frequencyA],
    ["frequencyB",_frequencyB],
    ["frequencyAText",_frequencyAText],
    ["frequencyBText",_frequencyBText],
    ["txPowerA",_txPowerA],
    ["txPowerB",_txPowerB],
    ["txPowerAText",_txPowerAText],
    ["txPowerBText",_txPowerBText],
    ["spatialA",_spatialA],
    ["spatialB",_spatialB],
    ["spatialAText",[_spatialA] call _getSpatialText],
    ["spatialBText",[_spatialB] call _getSpatialText],
    ["volumeA",_volumeA],
    ["volumeB",_volumeB],
    ["volumeAPercent",round (_volumeA * 100)],
    ["volumeBPercent",round (_volumeB * 100)],
    ["dualWatch",_dualWatch],
    ["modeText",if (_dualWatch isEqualTo 1) then {"DUAL"} else {"SINGLE"}],
    ["pttDown",_pttDown],
    ["receivingA",_receivingA],
    ["receivingB",_receivingB],
    ["transmittingA",_transmittingA],
    ["transmittingB",_transmittingB],
    ["selectedChannel",_selectedChannel],
    ["selectedChannelDisplay",_selectedChannel + 1],
    ["selectedFrequency",_selectedFrequency],
    ["selectedFrequencyText",_selectedFrequencyText],
    ["selectedTxPower",_selectedTxPower],
    ["selectedTxPowerText",_selectedTxPowerText],
    ["selectedSpatial",_selectedSpatial],
    ["selectedSpatialText",[_selectedSpatial] call _getSpatialText],
    ["selectedVolume",_selectedVolume],
    ["selectedVolumePercent",round (_selectedVolume * 100)],
    ["selectedReceiving",_selectedReceiving],
    ["selectedTransmitting",_selectedTransmitting]
];

_state
