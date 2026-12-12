params [
    ["_carrier",objNull,[objNull]],
    ["_connectorIndex",0,[0]]
];

if (isNull _carrier) exitWith {
    [0,0,0]
};

private _unit = _carrier getVariable [
    "UKSF_PRC163_carrierUnit",
    objNull
];

if (isNull _unit) exitWith {
    getPosASL _carrier
};

/*
    ACRE's CAManBase antenna position is LeftShoulder. Return the same position
    for the invisible carrier so RT2 behaves as a carried handheld endpoint.
*/
AGLToASL (
    _unit modelToWorld (
        _unit selectionPosition "LeftShoulder"
    )
)
