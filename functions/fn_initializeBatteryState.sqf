params [
    ["_radioId","",[""]],
    ["_record",[],[[]]]
];

private _pair = [
    toLower _radioId,
    player,
    false
] call UKSF_PRC163_fnc_resolvePair;

private _radioA = _pair param [0,"",[""]];
if (_radioA isEqualTo "") exitWith {false};

private _slot = [
    _radioA,
    player
] call UKSF_PRC163_fnc_getBatterySlot;

if (_slot < 1) exitWith {false};

private _installed = _record param [0,1,[0]];
private _serial = _record param [1,"",[""]];
private _charge = _record param [2,1,[0]];
private _health = _record param [3,1,[0]];

_installed = if (_installed isEqualTo 0) then {0} else {1};
_charge = (_charge max 0) min 1;
_health = (_health max 0) min 1;

if (_installed isEqualTo 0) then {
    _serial = "";
    _charge = 0;
};

if (
    _serial isEqualTo "" &&
    {_installed isEqualTo 1}
) then {
    private _uid = getPlayerUID player;
    if (_uid isEqualTo "") then {_uid = profileName};

    private _slotText = str _slot;
    while {count _slotText < 3} do {
        _slotText = "0" + _slotText;
    };

    _serial = format [
        "BAT-%1-%2",
        _uid,
        _slotText
    ];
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

/*
    The battery is physical to the PRC-163, not to each synthetic receiver.
    RT1 is the authoritative owner. Every battery helper resolves RT2 back to
    RT1, so duplicating charge/health over both networked ACRE endpoints is
    unnecessary cache/network churn.
*/
["prc163BatterySlot",_slot] call _setIfChanged;
["prc163BatteryInstalled",_installed] call _setIfChanged;
["prc163BatterySerial",_serial] call _setIfChanged;
["prc163BatteryCharge",_charge] call _setIfChanged;
["prc163BatteryHealth",_health] call _setIfChanged;
["prc163BatteryLowWarned",0] call _setIfChanged;
["prc163BatteryCriticalWarned",0] call _setIfChanged;
["prc163BatteryInitialized",true] call _setIfChanged;

true
