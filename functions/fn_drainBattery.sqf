params [
    ["_radioId","",[""]],
    ["_elapsedSeconds",0,[0]]
];

if !(
    missionNamespace getVariable [
        "UKSF_PRC163_BatteriesEnabled",
        true
    ]
) exitWith {0};

if (_elapsedSeconds <= 0) exitWith {0};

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
) exitWith {0};

if !([_radioA] call UKSF_PRC163_fnc_hasUsableBattery) exitWith {0};

private _powerA = [
    _radioA,
    "getOnOffState"
] call acre_sys_data_fnc_dataEvent;

private _powerB = [
    _radioB,
    "getOnOffState"
] call acre_sys_data_fnc_dataEvent;

if !(
    _powerA isEqualTo 1 ||
    {_powerA isEqualTo true} ||
    {_powerB isEqualTo 1} ||
    {_powerB isEqualTo true}
) exitWith {0};

private _charge = [
    _radioA,
    "getState",
    "prc163BatteryCharge"
] call acre_sys_data_fnc_dataEvent;

private _health = [
    _radioA,
    "getState",
    "prc163BatteryHealth"
] call acre_sys_data_fnc_dataEvent;

if (
    isNil "_charge" ||
    {!(_charge isEqualType 0)}
) then {_charge = 0};

if (
    isNil "_health" ||
    {!(_health isEqualType 0)}
) then {_health = 1};

_charge = (_charge max 0) min 1;
_health = (_health max 0.05) min 1;

private _baseLifeHours = missionNamespace getVariable [
    "UKSF_PRC163_BatteryLifeHours",
    12
];

if (_baseLifeHours <= 0) then {_baseLifeHours = 12};

private _multiplier = 1;

private _dualWatch = [
    _radioA,
    "getState",
    "prc163DualWatch"
] call acre_sys_data_fnc_dataEvent;

if (_dualWatch isEqualTo 1) then {
    _multiplier = _multiplier + (
        missionNamespace getVariable [
            "UKSF_PRC163_BatteryDualWatchExtra",
            0.25
        ]
    );
};

/*
    Native PRC-152 handleMultipleTransmissions maintains receivingSignal scratch
    on each physical endpoint. Consume that local scratch instead of generating
    networked receive-indicator state from a custom speaking-loop callback.
*/
private _signalA = [
    _radioA,
    "receivingSignal",
    0
] call acre_sys_data_fnc_getScratchData;

private _signalB = [
    _radioB,
    "receivingSignal",
    0
] call acre_sys_data_fnc_getScratchData;

private _receiveExtra = missionNamespace getVariable [
    "UKSF_PRC163_BatteryReceiveExtra",
    0.5
];

if (_signalA isEqualType 0 && {_signalA > 0}) then {
    _multiplier = _multiplier + _receiveExtra;
};

if (_signalB isEqualType 0 && {_signalB > 0}) then {
    _multiplier = _multiplier + _receiveExtra;
};

private _transmittingA = [
    _radioA,
    "getState",
    "prc163TransmittingA"
] call acre_sys_data_fnc_dataEvent;

private _transmittingB = [
    _radioA,
    "getState",
    "prc163TransmittingB"
] call acre_sys_data_fnc_dataEvent;

if (
    _transmittingA isEqualTo 1 ||
    {_transmittingB isEqualTo 1}
) then {
    _multiplier = _multiplier + (
        missionNamespace getVariable [
            "UKSF_PRC163_BatteryTransmitExtra",
            5
        ]
    );
};

private _drain = (
    _elapsedSeconds /
    (_baseLifeHours * 3600 * _health)
) * _multiplier;

private _newCharge = (
    _charge - _drain
) max 0;

private _lowThreshold = (
    (
        missionNamespace getVariable [
            "UKSF_PRC163_BatteryLowThreshold",
            0.1
        ]
    ) max 0
) min 1;

private _criticalThreshold = (
    (
        missionNamespace getVariable [
            "UKSF_PRC163_BatteryCriticalThreshold",
            0.05
        ]
    ) max 0
) min _lowThreshold;

private _lowWarned = [
    _radioA,
    "getState",
    "prc163BatteryLowWarned"
] call acre_sys_data_fnc_dataEvent;

private _criticalWarned = [
    _radioA,
    "getState",
    "prc163BatteryCriticalWarned"
] call acre_sys_data_fnc_dataEvent;

if (
    isNil "_lowWarned" ||
    {!(_lowWarned in [0,1])}
) then {_lowWarned = 0};

if (
    isNil "_criticalWarned" ||
    {!(_criticalWarned in [0,1])}
) then {_criticalWarned = 0};

if (_newCharge > _lowThreshold) then {
    _lowWarned = 0;
    _criticalWarned = 0;
};

if (
    _newCharge <= _lowThreshold &&
    {_newCharge > _criticalThreshold} &&
    {_lowWarned isEqualTo 0}
) then {
    [
        "Acre_GenericBeepLow",
        [0,0,0],
        [0,0,0],
        0.7,
        false
    ] call acre_sys_sounds_fnc_playSound;

    _lowWarned = 1;
};

if (
    _newCharge <= _criticalThreshold &&
    {_newCharge > 0} &&
    {_criticalWarned isEqualTo 0}
) then {
    [
        "Acre_GenericBeepLow",
        [0,0,0],
        [0,0,0],
        0.7,
        false
    ] call acre_sys_sounds_fnc_playSound;

    [{
        [
            "Acre_GenericBeepLow",
            [0,0,0],
            [0,0,0],
            0.7,
            false
        ] call acre_sys_sounds_fnc_playSound;
    },[],0.3] call CBA_fnc_waitAndExecute;

    [{
        [
            "Acre_GenericBeepLow",
            [0,0,0],
            [0,0,0],
            0.7,
            false
        ] call acre_sys_sounds_fnc_playSound;
    },[],0.6] call CBA_fnc_waitAndExecute;

    _lowWarned = 1;
    _criticalWarned = 1;
};

private _setIfChanged = {
    params ["_name","_value"];

    private _current = [
        _radioA,
        "getState",
        _name
    ] call acre_sys_data_fnc_dataEvent;

    if (
        isNil "_current" ||
        {!(_current isEqualTo _value)}
    ) then {
        [
            _radioA,
            "setState",
            [_name,_value]
        ] call acre_sys_data_fnc_dataEvent;
    };
};

["prc163BatteryCharge",_newCharge] call _setIfChanged;
["prc163BatteryHealth",_health] call _setIfChanged;
["prc163BatteryLowWarned",_lowWarned] call _setIfChanged;
["prc163BatteryCriticalWarned",_criticalWarned] call _setIfChanged;

missionNamespace setVariable [
    "UKSF_PRC163_lastBatteryDrain",
    [
        _radioA,
        _radioB,
        _elapsedSeconds,
        _multiplier,
        _drain,
        _charge,
        _newCharge
    ]
];

_drain
