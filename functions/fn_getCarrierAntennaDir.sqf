params [
    ["_carrier",objNull,[objNull]],
    ["_connectorIndex",0,[0]]
];

if (isNull _carrier) exitWith {
    [
        [0,1,0],
        [0,0,1]
    ]
};

private _unit = _carrier getVariable [
    "UKSF_PRC163_carrierUnit",
    objNull
];

if (isNull _unit) exitWith {
    [
        vectorDir _carrier,
        vectorUp _carrier
    ]
};

if !(isNil "acre_sys_components_fnc_getAntennaDirMan") exitWith {
    [
        _unit
    ] call acre_sys_components_fnc_getAntennaDirMan
};

[
    vectorDir (vehicle _unit),
    vectorUp (vehicle _unit)
]
