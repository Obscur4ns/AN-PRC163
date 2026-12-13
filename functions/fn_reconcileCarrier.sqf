if (!hasInterface) exitWith {false};

private _enabled = missionNamespace getVariable [
    "UKSF_PRC163_SingleInstancePilot",
    false
];

private _prefix = "acre_prc163_id_";
private _radioUnit = [] call UKSF_PRC163_fnc_getRadioUnit;

if (isNull _radioUnit) exitWith {false};

if (isNil "ACRE_EXTERNALLY_USED_MANPACK_RADIOS") then {
    ACRE_EXTERNALLY_USED_MANPACK_RADIOS = [];
};

private _radioExists = {
    params [["_radioId","",[""]]];

    _radioId = toLower _radioId;

    if (
        _radioId isEqualTo "" ||
        {isNil "acre_sys_radio_fnc_radioExists"}
    ) exitWith {
        false
    };

    [
        _radioId
    ] call acre_sys_radio_fnc_radioExists
};

private _setStateIfChanged = {
    params [
        ["_radioId","",[""]],
        ["_stateName","",[""]],
        "_desired"
    ];

    if (
        _radioId isEqualTo "" ||
        {_stateName isEqualTo ""}
    ) exitWith {false};

    private _current = [
        _radioId,
        "getState",
        _stateName
    ] call acre_sys_data_fnc_dataEvent;

    if (
        !isNil "_current" &&
        {_current isEqualTo _desired}
    ) exitWith {false};

    [
        _radioId,
        "setState",
        [
            _stateName,
            _desired
        ]
    ] call acre_sys_data_fnc_dataEvent;

    true
};

private _setCurrentChannelIfChanged = {
    params [
        ["_radioId","",[""]],
        ["_desired",-1,[0]]
    ];

    if (
        _radioId isEqualTo "" ||
        {_desired < 0}
    ) exitWith {false};

    private _current = [
        _radioId,
        "getCurrentChannel"
    ] call acre_sys_data_fnc_dataEvent;

    if (
        !isNil "_current" &&
        {_current isEqualType 0} &&
        {_current isEqualTo _desired}
    ) exitWith {false};

    [
        _radioId,
        "setCurrentChannel",
        _desired
    ] call acre_sys_data_fnc_dataEvent;

    true
};

private _removeExternal = {
    params [["_radioId","",[""]]];

    _radioId = toLower _radioId;
    if (_radioId isEqualTo "") exitWith {};

    ACRE_EXTERNALLY_USED_MANPACK_RADIOS =
        ACRE_EXTERNALLY_USED_MANPACK_RADIOS - [_radioId];

    if !(isNil "ACRE_ACCESSIBLE_RACK_RADIOS") then {
        ACRE_ACCESSIBLE_RACK_RADIOS =
            ACRE_ACCESSIBLE_RACK_RADIOS - [_radioId];
    };

    if !(isNil "ACRE_HEARABLE_RACK_RADIOS") then {
        ACRE_HEARABLE_RACK_RADIOS =
            ACRE_HEARABLE_RACK_RADIOS - [_radioId];
    };

    if !(isNil "ACRE_ACTIVE_EXTERNAL_RADIOS") then {
        ACRE_ACTIVE_EXTERNAL_RADIOS =
            ACRE_ACTIVE_EXTERNAL_RADIOS - [_radioId];
    };

    if !(isNil "ACRE_EXTERNALLY_USED_PERSONAL_RADIOS") then {
        ACRE_EXTERNALLY_USED_PERSONAL_RADIOS =
            ACRE_EXTERNALLY_USED_PERSONAL_RADIOS - [_radioId];
    };

    if !(isNil "ACRE_BLOCKED_TRANSMITTING_RADIOS") then {
        ACRE_BLOCKED_TRANSMITTING_RADIOS =
            ACRE_BLOCKED_TRANSMITTING_RADIOS - [_radioId];
    };
};

/*
    One invisible carrier per client. It is not an ACRE rack and does not
    appear in player inventory.
*/
private _carrier = missionNamespace getVariable [
    "UKSF_PRC163_carrier",
    objNull
];

if (
    isNull _carrier ||
    {typeOf _carrier isNotEqualTo "UKSF_PRC163_RT2Carrier"}
) then {
    _carrier = createVehicle [
        "UKSF_PRC163_RT2Carrier",
        getPosATL _radioUnit,
        [],
        0,
        "CAN_COLLIDE"
    ];

    ["carrierCreate"] call (localNamespace getVariable ["UKSF_PRC163_diagCount",{}]);
    _carrier allowDamage false;
    _carrier enableSimulationGlobal false;
    _carrier hideObjectGlobal true;

    _carrier setVariable [
        "UKSF_PRC163_carrierClientOwner",
        clientOwner,
        true
    ];

    _carrier setVariable [
        "UKSF_PRC163_carrierUID",
        getPlayerUID player,
        true
    ];

    missionNamespace setVariable [
        "UKSF_PRC163_carrier",
        _carrier
    ];

    diag_log format [
        "UKSF_PRC163 V2 CARRIER: created carrier=%1 owner=%2",
        netId _carrier,
        clientOwner
    ];
};

private _previousCarrierUnit = _carrier getVariable [
    "UKSF_PRC163_carrierUnit",
    objNull
];

if (
    _previousCarrierUnit isNotEqualTo _radioUnit ||
    {isNull (attachedTo _carrier)} ||
    {(attachedTo _carrier) isNotEqualTo _radioUnit}
) then {
    detach _carrier;

    _carrier attachTo [
        _radioUnit,
        [0,0,0]
    ];

    _carrier setVariable [
        "UKSF_PRC163_carrierUnit",
        _radioUnit,
        true
    ];
};

private _oldMap = missionNamespace getVariable [
    "UKSF_PRC163_endpointMap",
    createHashMap
];

if (!_enabled) exitWith {
    {
        private _entry = _oldMap getOrDefault [
            _x,
            []
        ];

        private _companion = toLower (
            _entry param [
                0,
                "",
                [""]
            ]
        );

        [
            _companion
        ] call _removeExternal;
    } forEach (
        keys _oldMap
    );

    missionNamespace setVariable [
        "UKSF_PRC163_endpointMap",
        createHashMap
    ];

    missionNamespace setVariable [
        "UKSF_PRC163_companionRadios",
        []
    ];

    missionNamespace setVariable [
        "UKSF_PRC163_companionStatus",
        "DISABLED"
    ];

    true
};

if (
    isNil "ACRE_DATA_SYNCED" ||
    {!ACRE_DATA_SYNCED}
) exitWith {
    missionNamespace setVariable [
        "UKSF_PRC163_companionStatus",
        "WAITING FOR ACRE DATA"
    ];

    false
};

private _gear = (
    [_radioUnit] call acre_sys_core_fnc_getGear
) apply {
    toLower _x
};

private _rawPrimaries = _gear select {
    _x find _prefix isEqualTo 0
};

private _deadPrimaries = _rawPrimaries select {
    !([
        _x
    ] call _radioExists)
};

private _primaryEntries = (
    _rawPrimaries select {
        [
            _x
        ] call _radioExists
    }
) apply {
    [
        parseNumber (
            _x select [
                count _prefix
            ]
        ),
        _x
    ]
};

_primaryEntries sort true;

private _primaries = _primaryEntries apply {
    _x select 1
};

if (_deadPrimaries isNotEqualTo []) then {
    private _deadLogged = missionNamespace getVariable [
        "UKSF_PRC163_deadRadioIdsLogged",
        []
    ];

    {
        if !(_x in _deadLogged) then {
            _deadLogged pushBack _x;

            diag_log format [
                "UKSF_PRC163 DEAD PRIMARY QUARANTINED: radio=%1",
                _x
            ];
        };
    } forEach _deadPrimaries;

    if ((count _deadLogged) > 128) then {
        _deadLogged deleteRange [
            0,
            (count _deadLogged) - 128
        ];
    };

    missionNamespace setVariable [
        "UKSF_PRC163_deadRadioIdsLogged",
        _deadLogged
    ];
};

/*
    Pool recovery is deliberately conservative. A dead pooled ID is kept in
    carrier cargo for ACRE lifetime safety but is not reused locally.
*/
private _pool = missionNamespace getVariable [
    "UKSF_PRC163_companionPool",
    []
];

_pool = _pool select {
    _x find _prefix isEqualTo 0 &&
    {
        [
            _x
        ] call _radioExists
    }
};

private _poolEntries = _pool apply {
    [
        parseNumber (
            _x select [
                count _prefix
            ]
        ),
        _x
    ]
};

_poolEntries sort true;
_pool = _poolEntries apply {_x select 1};

missionNamespace setVariable [
    "UKSF_PRC163_companionPool",
    _pool
];

/* Request at most one new ID at a time. */
private _pending = missionNamespace getVariable [
    "UKSF_PRC163_companionRequestPending",
    false
];

private _requestedAt = missionNamespace getVariable [
    "UKSF_PRC163_companionRequestAt",
    -1
];

if (
    _pending &&
    {_requestedAt >= 0} &&
    {diag_tickTime - _requestedAt > 15}
) then {
    missionNamespace setVariable [
        "UKSF_PRC163_companionRequestPending",
        false
    ];

    ["idTimeout"] call (localNamespace getVariable ["UKSF_PRC163_diagCount",{}]);
    _pending = false;

    diag_log "UKSF_PRC163 V2 CARRIER: companion ID request timed out; retry enabled.";
};

if (
    count _pool < count _primaries &&
    {!_pending}
) then {
    ["idRequest"] call (localNamespace getVariable ["UKSF_PRC163_diagCount",{}]);
    [
        "acre_getRadioId",
        [
            _carrier,
            "ACRE_PRC163",
            "UKSF_PRC163_carrierRadioIdReturned"
        ]
    ] call CBA_fnc_serverEvent;

    missionNamespace setVariable [
        "UKSF_PRC163_companionRequestPending",
        true
    ];

    missionNamespace setVariable [
        "UKSF_PRC163_companionRequestAt",
        diag_tickTime
    ];

    _pending = true;
};

/*
    Build desired pairs from physical slot order -> stable companion pool slot.
    A lifecycle replacement reuses the same RT2 ID instead of allocating a new
    rack/radio tombstone.
*/
private _pairCount = (
    count _primaries
) min (
    count _pool
);

private _desiredMap = createHashMap;
private _desiredCompanions = [];

for "_i" from 0 to (_pairCount - 1) do {
    private _primary = _primaries select _i;
    private _companion = _pool select _i;

    _desiredMap set [
        _primary,
        [
            _companion,
            "CARRIER"
        ]
    ];

    _desiredCompanions pushBackUnique _companion;
};

/*
    Retire old logical pair ownership without destroying the pooled RT2 ID.
*/
{
    private _oldPrimary = toLower _x;
    private _oldEntry = _oldMap getOrDefault [
        _x,
        []
    ];

    private _oldCompanion = toLower (
        _oldEntry param [
            0,
            "",
            [""]
        ]
    );

    private _newEntry = _desiredMap getOrDefault [
        _oldPrimary,
        []
    ];

    private _newCompanion = toLower (
        _newEntry param [
            0,
            "",
            [""]
        ]
    );

    if (_newCompanion isNotEqualTo _oldCompanion) then {
        ["bindingRetired"] call (localNamespace getVariable ["UKSF_PRC163_diagCount",{}]);
        private _pairIds = [
            _oldPrimary,
            _oldCompanion
        ] select {
            _x find _prefix isEqualTo 0
        };

        private _broadcast = toLower (
            missionNamespace getVariable [
                "ACRE_BROADCASTING_RADIOID",
                ""
            ]
        );

        private _remembered = toLower (
            missionNamespace getVariable [
                "UKSF_PRC163_pttRadio",
                ""
            ]
        );

        private _referenced = (
            _broadcast in _pairIds ||
            {_remembered in _pairIds}
        );

        if (
            _referenced &&
            {[_oldPrimary] call _radioExists} &&
            {[_oldCompanion] call _radioExists}
        ) then {
            [
                _oldPrimary,
                _radioUnit,
                false,
                _oldCompanion
            ] call UKSF_PRC163_fnc_normalizePairState;
        };

        if (
            _referenced &&
            {
                !(
                    missionNamespace getVariable [
                        "acre_sys_core_pttKeyDown",
                        false
                    ]
                )
            }
        ) then {
            if !(isNil "acre_sys_rpc_fnc_callRemoteProcedure") then {
                [
                    "stopRadioSpeaking",
                    ","
                ] call acre_sys_rpc_fnc_callRemoteProcedure;
            };

            if (
                toLower (
                    missionNamespace getVariable [
                        "ACRE_BROADCASTING_RADIOID",
                        ""
                    ]
                ) in _pairIds
            ) then {
                missionNamespace setVariable [
                    "ACRE_BROADCASTING_RADIOID",
                    ""
                ];
            };
        };

        if (_remembered in _pairIds) then {
            missionNamespace setVariable ["UKSF_PRC163_pttHeld",false];
            missionNamespace setVariable ["UKSF_PRC163_pttRadio",nil];
            missionNamespace setVariable ["UKSF_PRC163_pttLine",-1];
            missionNamespace setVariable ["UKSF_PRC163_pttPrimary",nil];
            missionNamespace setVariable ["UKSF_PRC163_pttRestoreRadio",nil];
            missionNamespace setVariable ["UKSF_PRC163_pttRestoreChannel",nil];
        };

        if !(_oldCompanion in _desiredCompanions) then {
            [
                _oldCompanion
            ] call _removeExternal;

            if (
                !isNil "acre_api_fnc_getMultiPushToTalkAssignment" &&
                {!isNil "acre_api_fnc_setMultiPushToTalkAssignment"}
            ) then {
                private _assignments = [] call acre_api_fnc_getMultiPushToTalkAssignment;
                private _filtered = _assignments select {
                    toLower _x isNotEqualTo _oldCompanion
                };

                if (_filtered isNotEqualTo _assignments) then {
                    [
                        _filtered
                    ] call acre_api_fnc_setMultiPushToTalkAssignment;
                };
            };
        };

        if ([_oldPrimary] call _radioExists) then {
            [_oldPrimary,"prc163CompanionRadio",""] call _setStateIfChanged;
            [_oldPrimary,"prc163CompanionRack",""] call _setStateIfChanged;
        };
    };
} forEach (
    keys _oldMap
);

/*
    Publish first so initializeState/resolvePair see the new pair immediately.
*/
missionNamespace setVariable [
    "UKSF_PRC163_endpointMap",
    _desiredMap
];

private _validCompanions = [];

{
    private _primary = _x;
    private _entry = _desiredMap get _primary;

    private _companion = toLower (
        _entry param [
            0,
            "",
            [""]
        ]
    );

    if (
        [_primary] call _radioExists &&
        {[_companion] call _radioExists}
    ) then {
        /*
            The companion is only exposed logically to ACRE. It is not in the
            unit's actual inventory.
        */
        [
            _companion
        ] call _removeExternal;

        ACRE_EXTERNALLY_USED_MANPACK_RADIOS pushBackUnique _companion;

        [_primary,"prc163PrimaryRadio",_primary] call _setStateIfChanged;
        [_primary,"prc163CompanionRadio",_companion] call _setStateIfChanged;
        [_primary,"prc163CompanionRack","CARRIER"] call _setStateIfChanged;
        [_primary,"prc163EndpointLine",0] call _setStateIfChanged;

        [_companion,"prc163PrimaryRadio",_primary] call _setStateIfChanged;
        [_companion,"prc163CompanionRadio",_companion] call _setStateIfChanged;
        [_companion,"prc163CompanionRack","CARRIER"] call _setStateIfChanged;
        [_companion,"prc163EndpointLine",1] call _setStateIfChanged;
        [_companion,"powerSource","BAT"] call _setStateIfChanged;

        private _initialized = [
            _primary,
            "getState",
            "prc163Initialized"
        ] call acre_sys_data_fnc_dataEvent;

        if (
            isNil "_initialized" ||
            {!_initialized}
        ) then {
            [
                _primary
            ] call UKSF_PRC163_fnc_initializeState;
        };

        private _channelA = [
            _primary,
            "getState",
            "prc163ChannelA"
        ] call acre_sys_data_fnc_dataEvent;

        private _channelB = [
            _primary,
            "getState",
            "prc163ChannelB"
        ] call acre_sys_data_fnc_dataEvent;

        if !(_channelA isEqualType 0) then {_channelA = 0};
        if !(_channelB isEqualType 0) then {_channelB = 0};

        private _pairPTTDown = (
            [
                _primary,
                "getState",
                "prc163PTTDown"
            ] call acre_sys_data_fnc_dataEvent
        ) isEqualTo 1;

        private _corePTTDown = missionNamespace getVariable [
            "acre_sys_core_pttKeyDown",
            false
        ];

        private _broadcast = toLower (
            missionNamespace getVariable [
                "ACRE_BROADCASTING_RADIOID",
                ""
            ]
        );

        private _remembered = toLower (
            missionNamespace getVariable [
                "UKSF_PRC163_pttRadio",
                ""
            ]
        );

        if (
            !_corePTTDown &&
            {
                _pairPTTDown ||
                {_broadcast in [_primary,_companion]} ||
                {_remembered in [_primary,_companion]}
            }
        ) then {
            [
                _primary,
                _radioUnit,
                false,
                _companion
            ] call UKSF_PRC163_fnc_normalizePairState;

            _pairPTTDown = false;
        };

        if (!_pairPTTDown) then {
            [_primary,_channelA] call _setCurrentChannelIfChanged;
            [_companion,_channelB] call _setCurrentChannelIfChanged;

            private _current = toLower (
                [] call acre_api_fnc_getCurrentRadio
            );

            if (_current isEqualTo _companion) then {
                [
                    _primary
                ] call acre_api_fnc_setCurrentRadio;
            };
        };

        _validCompanions pushBackUnique _companion;
    };
} forEach _primaries;

/* Remove stale PRC-163 companion exposure, but never touch real carried IDs. */
ACRE_EXTERNALLY_USED_MANPACK_RADIOS =
    ACRE_EXTERNALLY_USED_MANPACK_RADIOS select {
        private _radioId = toLower _x;

        _radioId find _prefix != 0 ||
        {_radioId in _validCompanions} ||
        {_radioId in _gear}
    };

missionNamespace setVariable [
    "UKSF_PRC163_companionRadios",
    _validCompanions
];

missionNamespace setVariable [
    "UKSF_PRC163_companionPending",
    createHashMap
];

missionNamespace setVariable [
    "UKSF_PRC163_primaryMissingSince",
    createHashMap
];

/* HMI/current-pointer stale-ID self-heal retained. */
private _validPairIds = [];

{
    _validPairIds pushBackUnique _x;

    private _entry = _desiredMap get _x;
    private _companion = toLower (
        _entry param [
            0,
            "",
            [""]
        ]
    );

    if !(_companion isEqualTo "") then {
        _validPairIds pushBackUnique _companion;
    };
} forEach (
    keys _desiredMap
);

private _guiRadio = uiNamespace getVariable [
    "UKSF_PRC163_guiRadio",
    ""
];

if !(_guiRadio isEqualType "") then {
    _guiRadio = "";
};

_guiRadio = toLower _guiRadio;

if (
    _guiRadio find _prefix isEqualTo 0 &&
    {!(_guiRadio in _validPairIds)}
) then {
    if !(isNull (findDisplay 16300)) then {
        closeDialog 0;
    };

    uiNamespace setVariable [
        "UKSF_PRC163_guiRadio",
        ""
    ];

    uiNamespace setVariable [
        "UKSF_PRC163_display",
        displayNull
    ];

    diag_log format [
        "UKSF_PRC163 HMI REBIND: cleared stale guiRadio=%1 valid=%2",
        _guiRadio,
        _validPairIds
    ];
};

private _activeRadio = missionNamespace getVariable [
    "UKSF_PRC163_activeRadio",
    ""
];

if !(_activeRadio isEqualType "") then {
    _activeRadio = "";
};

_activeRadio = toLower _activeRadio;

if (
    _activeRadio find _prefix isEqualTo 0 &&
    {!(_activeRadio in _validPairIds)}
) then {
    missionNamespace setVariable [
        "UKSF_PRC163_activeRadio",
        ""
    ];
};

missionNamespace setVariable [
    "UKSF_PRC163_companionStatus",
    format [
        "CARRIER ACTIVE %1/%2 | POOL %3",
        count (keys _desiredMap),
        count _primaries,
        count _pool
    ]
];

true
