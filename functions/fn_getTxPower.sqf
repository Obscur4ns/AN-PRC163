params [
    ["_radioId","",[""]],
    ["_line",-1,[0]]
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
) exitWith {-1};

if (_line isEqualTo -1) then {
    _line = [
        _radioA,
        "getState",
        "prc163SelectedLine"
    ] call acre_sys_data_fnc_dataEvent;
};

if !(_line in [0,1]) exitWith {-1};

private _target = [_radioA,_radioB] select _line;
private _stateName = ["prc163ChannelA","prc163ChannelB"] select _line;

private _channel = [
    _radioA,
    "getState",
    _stateName
] call acre_sys_data_fnc_dataEvent;

if !(_channel isEqualType 0) then {
    _channel = [
        _target,
        "getCurrentChannel"
    ] call acre_sys_data_fnc_dataEvent;
};

if !(_channel isEqualType 0) exitWith {-1};

private _data = [
    _target,
    "getChannelData",
    floor _channel
] call acre_sys_data_fnc_dataEvent;

if (
    isNil "_data" ||
    {!(_data isEqualType locationNull)}
) exitWith {-1};

private _power = _data getVariable ["power",-1];
if !(_power isEqualType 0) exitWith {-1};

_power
