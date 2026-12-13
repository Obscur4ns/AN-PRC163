params [
    ["_carrier",objNull,[objNull]],
    ["_radioId","",[""]],
    ["_returnId",-1,[0]],
    ["_replacementId","",[""]]
];

if (
    isNull _carrier ||
    {_radioId isEqualTo ""} ||
    {typeOf _carrier isNotEqualTo "UKSF_PRC163_RT2Carrier"}
) exitWith {
    false
};

_radioId = toLower _radioId;

/*
    ACRE's normal ID callbacks establish a local radio-data hash and an
    object->ID relation on every client. Mirror that exact requirement here.
*/
if (
    hasInterface &&
    {!(isNil "acre_sys_data_radioData")} &&
    {!(isNil "acre_sys_server_objectIdRelationTable")}
) then {
    if (
        isNil {
            acre_sys_data_radioData getVariable _radioId
        }
    ) then {
        acre_sys_data_radioData setVariable [
            _radioId,
            call acre_main_fnc_fastHashCreate
        ];
    };

    acre_sys_server_objectIdRelationTable setVariable [
        _radioId,
        [
            _carrier,
            _carrier
        ]
    ];
};

/*
    Correct the server-side relation immediately instead of waiting for the
    next ten-second ACRE master-ID full scan.
*/
if (
    isServer &&
    {!(isNil "acre_sys_server_masterIdTable")}
) then {
    acre_sys_server_masterIdTable setVariable [
        _radioId,
        [
            _carrier,
            _carrier
        ]
    ];
};

if (!hasInterface) exitWith {
    true
};

private _ownerClient = _carrier getVariable [
    "UKSF_PRC163_carrierClientOwner",
    -1
];

if (_ownerClient isNotEqualTo clientOwner) exitWith {
    true
};

/* Only the owning client modifies the carrier cargo and initializes RT2. */
private _cargo = getItemCargo _carrier;
private _cargoItems = _cargo param [0,[],[[]]];

if !(_radioId in _cargoItems) then {
    _carrier addItemCargoGlobal [
        _radioId,
        1
    ];
};

private _preset = [
    "ACRE_PRC163"
] call acre_sys_data_fnc_getRadioPresetName;

[
    _radioId,
    _preset
] call acre_sys_radio_fnc_initDefaultRadio;

private _pool = missionNamespace getVariable [
    "UKSF_PRC163_companionPool",
    []
];

private _poolIndex = _pool pushBackUnique _radioId;
if (_poolIndex < 0) then {
    ["idDuplicate"] call (localNamespace getVariable ["UKSF_PRC163_diagCount",{}]);
} else {
    ["idAdded"] call (localNamespace getVariable ["UKSF_PRC163_diagCount",{}]);
};

_pool = _pool apply {
    toLower _x
};

private _poolEntries = _pool apply {
    [
        parseNumber (
            _x select [
                count "acre_prc163_id_"
            ]
        ),
        _x
    ]
};

_poolEntries sort true;

_pool = _poolEntries apply {
    _x select 1
};

missionNamespace setVariable [
    "UKSF_PRC163_companionPool",
    _pool
];

missionNamespace setVariable [
    "UKSF_PRC163_companionRequestPending",
    false
];

missionNamespace setVariable [
    "UKSF_PRC163_companionRequestAt",
    -1
];

private _radioUnit = _carrier getVariable [
    "UKSF_PRC163_carrierUnit",
    player
];

[
    "acre_acknowledgeId",
    [
        _radioId,
        _radioUnit
    ]
] call CBA_fnc_serverEvent;

diag_log format [
    "UKSF_PRC163 V2 CARRIER: allocated RT2 endpoint=%1 carrier=%2 pool=%3",
    _radioId,
    netId _carrier,
    _pool
];

true
