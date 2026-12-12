params [
    ["_transmittingRadio","",[""]],
    ["_receivingRadio","",[""]]
];

_transmittingRadio = toLower _transmittingRadio;
_receivingRadio = toLower _receivingRadio;

if (
    _transmittingRadio isEqualTo "" ||
    {_receivingRadio isEqualTo ""}
) exitWith {
    false
};

private _prefix = "acre_prc163_id_";

/* Ordinary ACRE radios take the native path immediately. */
if (_receivingRadio find _prefix != 0) exitWith {
    [
        _transmittingRadio,
        _receivingRadio
    ] call acre_sys_modes_fnc_sc_muting
};

if !(
    missionNamespace getVariable [
        "UKSF_PRC163_SingleInstancePilot",
        false
    ]
) exitWith {
    /* Legacy mode keeps native historical behavior. */
    [
        _transmittingRadio,
        _receivingRadio
    ] call acre_sys_modes_fnc_sc_muting
};

private _lookup = missionNamespace getVariable [
    "UKSF_PRC163_pairLookup",
    createHashMap
];

private _pair = _lookup getOrDefault [
    _receivingRadio,
    []
];

if ((count _pair) < 4) exitWith {
    [
        _transmittingRadio,
        _receivingRadio
    ] call acre_sys_modes_fnc_sc_muting
};

private _radioA = toLower (_pair param [0,"",[""]]);
private _radioB = toLower (_pair param [1,"",[""]]);
private _receivingLine = _pair param [2,-1,[0]];

if (
    !(_receivingLine in [0,1]) ||
    {_radioA isEqualTo ""} ||
    {_radioB isEqualTo ""} ||
    {isNil "acre_sys_radio_fnc_radioExists"} ||
    {!([_radioA] call acre_sys_radio_fnc_radioExists)} ||
    {!([_radioB] call acre_sys_radio_fnc_radioExists)}
) exitWith {
    false
};

private _dualWatch = [
    _radioA,
    "getState",
    "prc163DualWatch"
] call acre_sys_data_fnc_dataEvent;

if !(_dualWatch in [0,1]) then {
    _dualWatch = 0;
};

private _selectedLine = [
    _radioA,
    "getState",
    "prc163SelectedLine"
] call acre_sys_data_fnc_dataEvent;

if !(_selectedLine in [0,1]) then {
    _selectedLine = 0;
};

if (
    _dualWatch isEqualTo 0 &&
    {_receivingLine isNotEqualTo _selectedLine}
) exitWith {
    false
};

/*
    Pair/line ownership is the only PRC-163-specific rule. Once the line is
    allowed, let ACRE's native single-channel muting implementation decide
    mode/frequency compatibility.
*/
[
    _transmittingRadio,
    _receivingRadio
] call acre_sys_modes_fnc_sc_muting
