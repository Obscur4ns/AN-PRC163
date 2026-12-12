params [
    ["_radioId","",[""]],
    ["_line",-1,[0]],
    ["_powerMilliwatts",-1,[0]]
];

if !(_powerMilliwatts in [250,500,1000,2500,5000]) exitWith {false};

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
) exitWith {false};

if (_line isEqualTo -1) then {
    _line = [
        _radioA,
        "getState",
        "prc163SelectedLine"
    ] call acre_sys_data_fnc_dataEvent;
};

if !(_line in [0,1]) exitWith {false};

private _target = [_radioA,_radioB] select _line;
private _stateName = ["prc163ChannelA","prc163ChannelB"] select _line;

private _channel = [
    _radioA,
    "getState",
    _stateName
] call acre_sys_data_fnc_dataEvent;

private _channels = [
    _target,
    "getState",
    "channels"
] call acre_sys_data_fnc_dataEvent;

if !(_channels isEqualType []) exitWith {false};

private _count = (count _channels) min 99;
if (
    !(_channel isEqualType 0) ||
    {_channel < 0} ||
    {_channel >= _count}
) then {
    _channel = [
        _target,
        "getCurrentChannel"
    ] call acre_sys_data_fnc_dataEvent;
};

if (
    !(_channel isEqualType 0) ||
    {_channel < 0} ||
    {_channel >= _count}
) exitWith {false};

_channel = floor _channel;
private _channelData = _channels param [_channel,locationNull];
if (isNull _channelData) exitWith {false};

if (
    (_channelData getVariable ["power",-1])
    isEqualTo _powerMilliwatts
) exitWith {true};

_channelData setVariable ["power",_powerMilliwatts];
_channels set [_channel,_channelData];

[
    _target,
    "setState",
    ["channels",_channels]
] call acre_sys_data_fnc_dataEvent;

private _verify = [
    _target,
    "getChannelData",
    _channel
] call acre_sys_data_fnc_dataEvent;

if (
    isNil "_verify" ||
    {!(_verify isEqualType locationNull)}
) exitWith {
    false
};

(
    _verify getVariable ["power",-1]
) isEqualTo _powerMilliwatts
