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
    private _v = [_radioA,"getState",_name] call acre_sys_data_fnc_dataEvent;
    if (isNil "_v") then {_default} else {_v}
};

private _repair = {
    params ["_name","_value"];
    {
        private _current = [_x,"getState",_name] call acre_sys_data_fnc_dataEvent;
        if (isNil "_current" || {!(_current isEqualTo _value)}) then {
            [_x,"setState",[_name,_value]] call acre_sys_data_fnc_dataEvent;
        };
    } forEach [_radioA,_radioB];
};

private _selectedLine = ["prc163SelectedLine",0] call _read;
if !(_selectedLine in [0,1]) then {_selectedLine = 0};

private _page = toUpper (["prc163HMIPage","HOME"] call _read);
if !(_page in ["HOME","MENU","RTSELECT","PRESET","VOLUME","AUDIO","TXPOWER","STATUS"]) then {_page = "HOME"};

private _cursor = ["prc163HMICursor",0] call _read;
if !(_cursor isEqualType 0) then {_cursor = 0};
_cursor = floor (_cursor max 0 min 7);

private _inputBuffer = ["prc163HMIInputBuffer",""] call _read;
if !(_inputBuffer isEqualType "") then {_inputBuffer = ""};
_inputBuffer = toString ((toArray _inputBuffer) select {_x >= 48 && {_x <= 57}});
if ((count _inputBuffer) > 2) then {_inputBuffer = _inputBuffer select [0,2]};

private _editing = ["prc163HMIEditing",0] call _read;
_editing = if (_editing isEqualTo 1 || {_editing isEqualTo true}) then {1} else {0};

if !(_page isEqualTo "PRESET") then {
    _inputBuffer = "";
    _editing = 0;
};

["prc163SelectedLine",_selectedLine] call _repair;
["prc163HMIPage",_page] call _repair;
["prc163HMICursor",_cursor] call _repair;
["prc163HMIInputBuffer",_inputBuffer] call _repair;
["prc163HMIEditing",_editing] call _repair;

createHashMapFromArray [
    ["radioId",[_radioA,_radioB] select _selectedLine],
    ["radioA",_radioA],
    ["radioB",_radioB],
    ["physicalSlot",[_radioA] call UKSF_PRC163_fnc_getBatterySlot],
    ["selectedLine",_selectedLine],
    ["selectedLineName",["R/T 1","R/T 2"] select _selectedLine],
    ["page",_page],
    ["cursor",_cursor],
    ["inputBuffer",_inputBuffer],
    ["editing",_editing],
    ["isEditing",_editing isEqualTo 1]
]
