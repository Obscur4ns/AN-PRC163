params [
    ["_radioId","",[""]],
    ["_line",0,[0]],
    ["_channel",0,[0]]
];

if !(_line in [0,1]) exitWith {false};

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

private _target = [_radioA,_radioB] select _line;
private _channels = [
    _target,
    "getState",
    "channels"
] call acre_sys_data_fnc_dataEvent;

if !(_channels isEqualType []) exitWith {false};

private _presetCount = (count _channels) min 99;
_channel = floor _channel;

if (
    _channel < 0 ||
    {_channel >= _presetCount}
) exitWith {false};

private _current = [
    _target,
    "getCurrentChannel"
] call acre_sys_data_fnc_dataEvent;

if !(
    _current isEqualType 0 &&
    {_current isEqualTo _channel}
) then {
    [
        _target,
        "setCurrentChannel",
        _channel
    ] call acre_sys_data_fnc_dataEvent;
};

private _stateName = ["prc163ChannelA","prc163ChannelB"] select _line;

{
    private _stored = [
        _x,
        "getState",
        _stateName
    ] call acre_sys_data_fnc_dataEvent;

    if !(
        _stored isEqualType 0 &&
        {_stored isEqualTo _channel}
    ) then {
        [
            _x,
            "setState",
            [_stateName,_channel]
        ] call acre_sys_data_fnc_dataEvent;
    };
} forEach [_radioA,_radioB];

true
