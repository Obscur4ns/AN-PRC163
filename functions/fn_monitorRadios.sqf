if (!hasInterface) exitWith {};
if (
    isNil "UKSF_PRC163_staleRemoteSpeakingEH" &&
    {!(isNil "CBA_fnc_addEventHandler")}
) then {
    UKSF_PRC163_staleRemoteSpeakingEH = [
        "acre_remoteStartedSpeaking",
        {
            params ["_unit","_speakingType","_radioId"];

            if !(_radioId isEqualType "") exitWith {};
            _radioId = toLower _radioId;

            if (
                _radioId find "acre_prc163_id_" isEqualTo 0 &&
                {!(isNil "acre_sys_radio_fnc_radioExists")} &&
                {!([_radioId] call acre_sys_radio_fnc_radioExists)}
            ) then {
                private _now = diag_tickTime;
                private _last = missionNamespace getVariable [
                    "UKSF_PRC163_lastStaleRemoteSpeakingLog",
                    createHashMap
                ];
                private _lastAt = _last getOrDefault [_radioId,-10];

                if (_now - _lastAt >= 5) then {
                    _last set [_radioId,_now];
                    missionNamespace setVariable [
                        "UKSF_PRC163_lastStaleRemoteSpeakingLog",
                        _last
                    ];

                    diag_log format [
                        "UKSF_PRC163 STALE REMOTE RADIO: unit=%1 netId=%2 type=%3 radio=%4 map=%5 companions=%6",
                        if (isNull _unit) then {"<NULL>"} else {name _unit},
                        if (isNull _unit) then {""} else {netId _unit},
                        _speakingType,
                        _radioId,
                        missionNamespace getVariable [
                            "UKSF_PRC163_endpointMap",
                            createHashMap
                        ],
                        missionNamespace getVariable [
                            "UKSF_PRC163_companionRadios",
                            []
                        ]
                    ];
                };
            };
        }
    ] call CBA_fnc_addEventHandler;
};


// Measure the entire tick, including early exits in the individual callbacks.
private _registerTick = {
    params ["_task","_delay","_name"];
    [{
        params ["_args"];
        _args params ["_task","_name"];
        private _record = localNamespace getVariable "UKSF_PRC163_diagTime";
        if (isNil "_record") exitWith {call _task};
        private _started = diag_tickTime;
        call _task;
        [_name,diag_tickTime - _started] call _record;
    },_delay,[_task,_name]] call CBA_fnc_addPerFrameHandler;
};

[{
    [] call UKSF_PRC163_fnc_reconcileCarrier;
},0.5,"carrier"] call _registerTick;

[{
    if (isNull player) exitWith {};

    private _zeusDisplay = findDisplay 312;

    if (isNull _zeusDisplay) exitWith {};

    private _keyUpId = _zeusDisplay getVariable [
        "UKSF_PRC163_zeusPTTKeyUpEH",
        -1
    ];

    if (_keyUpId < 0) then {
        private _broadcastAtOpen = toLower (missionNamespace getVariable ["ACRE_BROADCASTING_RADIOID",""]);
        private _rememberedAtOpen = toLower (missionNamespace getVariable ["UKSF_PRC163_pttRadio",""]);
        private _heldPRC = if (_broadcastAtOpen find "acre_prc163_id_" isEqualTo 0) then {_broadcastAtOpen} else {_rememberedAtOpen};
        if (_heldPRC find "acre_prc163_id_" isEqualTo 0) then {
            [_heldPRC,player,true] call UKSF_PRC163_fnc_normalizePairState;
        };

        _keyUpId = _zeusDisplay displayAddEventHandler [
            "KeyUp",
            {
                params [
                    "_display",
                    "_key"
                ];

                private _prefix = "acre_prc163_id_";

                private _broadcastRadio = toLower (
                    missionNamespace getVariable [
                        "ACRE_BROADCASTING_RADIOID",
                        ""
                    ]
                );

                private _rememberedRadio = toLower (
                    missionNamespace getVariable [
                        "UKSF_PRC163_pttRadio",
                        ""
                    ]
                );

                if (
                    _broadcastRadio find _prefix != 0 &&
                    {_rememberedRadio find _prefix != 0}
                ) exitWith {
                    false
                };

                private _activePTT = missionNamespace getVariable [
                    "ACRE_ACTIVE_PTTKEY",
                    -2
                ];

                private _actionName = switch (_activePTT) do {
                    case -1: {
                        "DefaultPTTKey"
                    };

                    case 0: {
                        "AltPTTKey1"
                    };

                    case 1: {
                        "AltPTTKey2"
                    };

                    case 2: {
                        "AltPTTKey3"
                    };

                    default {
                        ""
                    };
                };

                if (_actionName isEqualTo "") exitWith {
                    false
                };

                private _keybind = [
                    "ACRE2",
                    _actionName
                ] call CBA_fnc_getKeybind;

                if (isNil "_keybind") exitWith {
                    false
                };

                private _bindings = _keybind param [
                    8,
                    []
                ];

                if (_bindings isEqualTo []) then {
                    _bindings = [
                        _keybind param [
                            5,
                            [
                                -1,
                                [
                                    false,
                                    false,
                                    false
                                ]
                            ]
                        ]
                    ];
                };

                private _releasedPTT = _bindings findIf {
                    (
                        _x param [
                            0,
                            -1
                        ]
                    ) isEqualTo _key
                } >= 0;

                if (_releasedPTT) then {
                    [] call acre_sys_core_fnc_handleMultiPttKeyPressUp;
                };

                false
            }
        ];

        _zeusDisplay setVariable [
            "UKSF_PRC163_zeusPTTKeyUpEH",
            _keyUpId
        ];
    };

    private _unloadId = _zeusDisplay getVariable [
        "UKSF_PRC163_zeusPTTUnloadEH",
        -1
    ];

    if (_unloadId < 0) then {
        _unloadId = _zeusDisplay displayAddEventHandler [
            "Unload",
            {
                private _prefix = "acre_prc163_id_";

                private _broadcastRadio = toLower (
                    missionNamespace getVariable [
                        "ACRE_BROADCASTING_RADIOID",
                        ""
                    ]
                );

                private _rememberedRadio = toLower (
                    missionNamespace getVariable [
                        "UKSF_PRC163_pttRadio",
                        ""
                    ]
                );

                if (
                    _broadcastRadio find _prefix isEqualTo 0 ||
                    {_rememberedRadio find _prefix isEqualTo 0}
                ) then {
                    [] call acre_sys_core_fnc_handleMultiPttKeyPressUp;
                };
            }
        ];

        _zeusDisplay setVariable [
            "UKSF_PRC163_zeusPTTUnloadEH",
            _unloadId
        ];
    };
},0.1,"zeus"] call _registerTick;

[{
    if (isNull player) exitWith {};

    private _radioExists = {
        params [
            ["_radioId","",[""]]
        ];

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
            [_stateName,_desired]
        ] call acre_sys_data_fnc_dataEvent;

        true
    };

    private _setCurrentChannelIfChanged = {
        params [
            ["_radioId","",[""]],
            ["_desired",-1,[0]]
        ];

        if (_desired < 0) exitWith {false};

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

    private _pilotEnabled = missionNamespace getVariable [
        "UKSF_PRC163_SingleInstancePilot",
        false
    ];

    if (_pilotEnabled) exitWith {
        private _now = diag_tickTime;
        private _prefix = "acre_prc163_id_";

        private _drainTimes = missionNamespace getVariable [
            "UKSF_PRC163_batteryDrainTimes",
            createHashMap
        ];

        private _map = missionNamespace getVariable [
            "UKSF_PRC163_endpointMap",
            createHashMap
        ];

        private _radios = keys _map;

        _radios = _radios select {
            private _radioA = toLower _x;
            private _entry = _map getOrDefault [
                _radioA,
                []
            ];

            private _radioB = toLower (
                _entry param [
                    0,
                    "",
                    [""]
                ]
            );

            (
                _radioA find _prefix isEqualTo 0 &&
                {_radioB find _prefix isEqualTo 0} &&
                {[_radioA] call _radioExists} &&
                {[_radioB] call _radioExists}
            )
        };

        _radios sort true;

        if (
            _radios isNotEqualTo [] &&
            {
                !(
                    missionNamespace getVariable [
                        "UKSF_PRC163_batteryLoadRequested",
                        false
                    ]
                )
            }
        ) then {
            missionNamespace setVariable [
                "UKSF_PRC163_batteryLoadRequested",
                true
            ];

            ["loadSent"] call (localNamespace getVariable ["UKSF_PRC163_diagCount",{}]);
            [
                player
            ] remoteExecCall [
                "UKSF_PRC163_fnc_serverLoadBatteryRecords",
                2
            ];
        };

        private _lastLoad = missionNamespace getVariable [
            "UKSF_PRC163_lastBatteryLoad",
            [[],false]
        ];

        private _loadedRecords = _lastLoad param [
            0,
            [],
            [[]]
        ];

        private _processed = 0;
        private _shutdown = 0;

        {
            private _radioA = _x;
            private _entry = _map getOrDefault [
                _radioA,
                []
            ];

            private _radioB = toLower (
                _entry param [
                    0,
                    "",
                    [""]
                ]
            );

            if (
                !(_radioB isEqualTo "") &&
                {_radioB find _prefix isEqualTo 0} &&
                {[_radioA] call _radioExists} &&
                {[_radioB] call _radioExists}
            ) then {
                private _pairRadios = [
                    _radioA,
                    _radioB
                ];

                private _initialized = [
                    _radioA,
                    "getState",
                    "prc163Initialized"
                ] call acre_sys_data_fnc_dataEvent;

                if (
                    isNil "_initialized" ||
                    {!_initialized}
                ) then {
                    [
                        _radioA
                    ] call UKSF_PRC163_fnc_initializeState;
                };

                private _batteryInitialized = [
                    _radioA,
                    "getState",
                    "prc163BatteryInitialized"
                ] call acre_sys_data_fnc_dataEvent;

                if (
                    isNil "_batteryInitialized" ||
                    {!_batteryInitialized}
                ) then {
                    [
                        _radioA,
                        []
                    ] call UKSF_PRC163_fnc_initializeBatteryState;

                    private _slot = [
                        _radioA
                    ] call UKSF_PRC163_fnc_getBatterySlot;

                    private _recordIndex = _loadedRecords findIf {
                        (
                            _x param [
                                0,
                                -1,
                                [0]
                            ]
                        ) isEqualTo _slot
                    };

                    if (_recordIndex >= 0) then {
                        private _record = (
                            _loadedRecords select _recordIndex
                        );

                        [
                            _radioA,
                            [
                                _record param [1,1,[0]],
                                _record param [2,"",[""]],
                                _record param [3,1,[0]],
                                _record param [4,1,[0]]
                            ]
                        ] call UKSF_PRC163_fnc_initializeBatteryState;
                    };
                };

                private _lastDrain = _drainTimes get _radioA;

                if (isNil "_lastDrain") then {
                    _lastDrain = _now;
                    _drainTimes set [_radioA,_now];
                };

                private _elapsedSinceDrain = (_now - _lastDrain) max 0;

                if (_elapsedSinceDrain >= 5) then {
                    private _elapsed = _elapsedSinceDrain min 5;
                    _drainTimes set [_radioA,_lastDrain + _elapsed];

                    [
                        _radioA,
                        _elapsed
                    ] call UKSF_PRC163_fnc_drainBattery;
                };

                private _hasBattery = [
                    _radioA
                ] call UKSF_PRC163_fnc_hasUsableBattery;

                private _poweredIndex = _pairRadios findIf {
                    private _powerState = [
                        _x,
                        "getOnOffState"
                    ] call acre_sys_data_fnc_dataEvent;

                    _powerState isEqualTo 1 ||
                    {_powerState isEqualTo true}
                };

                if (
                    !_hasBattery &&
                    {_poweredIndex >= 0}
                ) then {
                    private _rememberedPTT = toLower (
                        missionNamespace getVariable [
                            "UKSF_PRC163_pttRadio",
                            ""
                        ]
                    );

                    private _pttIndex = _pairRadios findIf {
                        private _pttDown = [
                            _x,
                            "getState",
                            "prc163PTTDown"
                        ] call acre_sys_data_fnc_dataEvent;

                        _pttDown isEqualTo 1
                    };

                    if (
                        _rememberedPTT in _pairRadios ||
                        {_pttIndex >= 0}
                    ) then {
                        private _releaseRadio = if (
                            _rememberedPTT in _pairRadios
                        ) then {
                            _rememberedPTT
                        } else {
                            _pairRadios select _pttIndex
                        };

                        [
                            _releaseRadio
                        ] call UKSF_PRC163_fnc_handlePTTUp;
                    };

                    {
                        [
                            _x,
                            "setOnOffState",
                            0
                        ] call acre_sys_data_fnc_dataEvent;

                        [
                            _x,
                            "setState",
                            [
                                "prc163PTTDown",
                                0
                            ]
                        ] call acre_sys_data_fnc_dataEvent;

                        [
                            _x,
                            "setState",
                            [
                                "prc163ReceivingA",
                                0
                            ]
                        ] call acre_sys_data_fnc_dataEvent;

                        [
                            _x,
                            "setState",
                            [
                                "prc163ReceivingB",
                                0
                            ]
                        ] call acre_sys_data_fnc_dataEvent;

                        [
                            _x,
                            "setState",
                            [
                                "prc163TransmittingA",
                                0
                            ]
                        ] call acre_sys_data_fnc_dataEvent;

                        [
                            _x,
                            "setState",
                            [
                                "prc163TransmittingB",
                                0
                            ]
                        ] call acre_sys_data_fnc_dataEvent;
                    } forEach _pairRadios;

                    private _warnedIndex = _pairRadios findIf {
                        private _warned = [
                            _x,
                            "getState",
                            "prc163BatteryShutdownWarned"
                        ] call acre_sys_data_fnc_dataEvent;

                        _warned isEqualTo 1
                    };

                    if (_warnedIndex < 0) then {
                        private _slot = [
                            _radioA,
                            player
                        ] call UKSF_PRC163_fnc_getBatterySlot;

                        private _slotText = if (_slot > 0) then {
                            str _slot
                        } else {
                            "?"
                        };

                        [
                            format [
                                "<t align='center'>AN/PRC-163 %1<br/><t size='0.85'>BATTERY DEPLETED - RADIO OFF</t></t>",
                                _slotText
                            ],
                            1.5,
                            player,
                            10
                        ] call UKSF_PRC163_fnc_notifyStatus;
                    };

                    {
                        [
                            _x,
                            "setState",
                            [
                                "prc163BatteryShutdownWarned",
                                1
                            ]
                        ] call acre_sys_data_fnc_dataEvent;
                    } forEach _pairRadios;

                    [
                        false
                    ] call UKSF_PRC163_fnc_saveBatteryRecords;

                    _shutdown = _shutdown + 1;
                };

                _processed = _processed + 1;
            };
        } forEach _radios;

        {
            if !(_x in _radios) then {
                _drainTimes deleteAt _x;
            };
        } forEach (
            keys _drainTimes
        );

        missionNamespace setVariable [
            "UKSF_PRC163_batteryDrainTimes",
            _drainTimes
        ];

        missionNamespace setVariable [
            "UKSF_PRC163_lastPilotBatteryTick",
            [
                _now,
                count _radios,
                _processed,
                _shutdown
            ]
        ];
    };

    private _now = diag_tickTime;

    private _drainTimes = missionNamespace getVariable [
        "UKSF_PRC163_batteryDrainTimes",
        createHashMap
    ];

    private _gearRadios = [player] call acre_sys_core_fnc_getGear;

    private _radios = _gearRadios select {
        _x find "acre_prc163_id_" == 0 &&
        {[_x] call _radioExists}
    };

    if (
        !isNil "acre_api_fnc_getMultiPushToTalkAssignment" &&
        {!isNil "acre_api_fnc_setMultiPushToTalkAssignment"}
    ) then {
        private _prefix = "acre_prc163_id_";
        private _availableRadios = [];

        {
            private _radioId = toLower _x;

            if !(_radioId isEqualTo "") then {
                if (
                    _radioId find _prefix isEqualTo 0
                ) then {
                    if ([_radioId] call _radioExists) then {
                        _availableRadios pushBackUnique _radioId;
                    };
                } else {
                    _availableRadios pushBackUnique _radioId;
                };
            };
        } forEach (
            _gearRadios +
            (
                [] call acre_api_fnc_getCurrentRadioList
            )
        );

        private _assignments = (
            [] call acre_api_fnc_getMultiPushToTalkAssignment
        ) apply {
            toLower _x
        };

        private _actualPTT = _assignments select [
            0,
            (count _assignments) min 3
        ];

        private _currentRadio = [] call acre_api_fnc_getCurrentRadio;

        if !(_currentRadio isEqualType "") then {
            _currentRadio = "";
        };

        _currentRadio = toLower _currentRadio;

        private _activeRadio = missionNamespace getVariable [
            "UKSF_PRC163_activeRadio",
            _currentRadio
        ];

        if !(_activeRadio isEqualType "") then {
            _activeRadio = _currentRadio;
        };

        _activeRadio = toLower _activeRadio;

        if !(_activeRadio in _availableRadios) then {
            _activeRadio = _currentRadio;
        };

        private _endpointMap = missionNamespace getVariable [
            "UKSF_PRC163_endpointMap",
            createHashMap
        ];

        private _resolvePair = {
            params [
                ["_sourceRadio","",[""]]
            ];

            private _radioA = "";
            private _radioB = "";

            _sourceRadio = toLower _sourceRadio;

            if (
                !(_sourceRadio isEqualTo "") &&
                {_sourceRadio find _prefix isEqualTo 0} &&
                {[_sourceRadio] call _radioExists}
            ) then {
                private _statePrimary = [
                    _sourceRadio,
                    "getState",
                    "prc163PrimaryRadio"
                ] call acre_sys_data_fnc_dataEvent;

                if (
                    !isNil "_statePrimary" &&
                    {_statePrimary isEqualType ""}
                ) then {
                    _radioA = toLower _statePrimary;
                };

                private _stateCompanion = [
                    _sourceRadio,
                    "getState",
                    "prc163CompanionRadio"
                ] call acre_sys_data_fnc_dataEvent;

                if (
                    !isNil "_stateCompanion" &&
                    {_stateCompanion isEqualType ""}
                ) then {
                    _radioB = toLower _stateCompanion;
                };
            };

            if (
                _radioA isEqualTo "" ||
                {_radioB isEqualTo ""}
            ) then {
                private _entry = _endpointMap getOrDefault [
                    _sourceRadio,
                    []
                ];

                if !(_entry isEqualTo []) then {
                    _radioA = _sourceRadio;
                    _radioB = toLower (
                        _entry param [
                            0,
                            "",
                            [""]
                        ]
                    );
                } else {
                    private _mapKeys = keys _endpointMap;
                    private _primaryIndex = _mapKeys findIf {
                        private _candidateEntry = _endpointMap getOrDefault [
                            _x,
                            []
                        ];

                        toLower (
                            _candidateEntry param [
                                0,
                                "",
                                [""]
                            ]
                        ) isEqualTo _sourceRadio
                    };

                    if (_primaryIndex >= 0) then {
                        _radioA = toLower (
                            _mapKeys select _primaryIndex
                        );

                        private _primaryEntry = _endpointMap getOrDefault [
                            _radioA,
                            []
                        ];

                        _radioB = toLower (
                            _primaryEntry param [
                                0,
                                "",
                                [""]
                            ]
                        );
                    };
                };
            };

            if (
                _radioA isEqualTo "" ||
                {_radioB isEqualTo ""} ||
                {_radioA isEqualTo _radioB} ||
                {!(_radioA in _availableRadios)} ||
                {!(_radioB in _availableRadios)} ||
                {!([_radioA] call _radioExists)} ||
                {!([_radioB] call _radioExists)}
            ) then {
                _radioA = "";
                _radioB = "";
            };

            [
                _radioA,
                _radioB
            ]
        };

        private _pair = [
            _activeRadio
        ] call _resolvePair;

        if (
            (_pair select 0) isEqualTo "" ||
            {(_pair select 1) isEqualTo ""}
        ) then {
            _pair = [
                _currentRadio
            ] call _resolvePair;
        };

        if (
            (_pair select 0) isEqualTo "" ||
            {(_pair select 1) isEqualTo ""}
        ) then {
            private _mapKeys = keys _endpointMap;
            _mapKeys sort true;

            {
                if (
                    (_pair select 0) isEqualTo "" ||
                    {(_pair select 1) isEqualTo ""}
                ) then {
                    private _candidatePair = [
                        _x
                    ] call _resolvePair;

                    if (
                        !(
                            (_candidatePair select 0) isEqualTo ""
                        ) &&
                        {
                            !(
                                (_candidatePair select 1) isEqualTo ""
                            )
                        }
                    ) then {
                        _pair = _candidatePair;
                    };
                };
            } forEach _mapKeys;
        };

        private _radioA = _pair select 0;
        private _radioB = _pair select 1;

        if (
            !(_radioA isEqualTo "") &&
            {!(_radioB isEqualTo "")}
        ) then {
            private _desiredPTT = [
                _radioA,
                _radioB
            ];

            private _thirdIndex = _assignments findIf {
                !(_x in _desiredPTT) &&
                {_x in _availableRadios}
            };

            if (_thirdIndex >= 0) then {
                _desiredPTT pushBack (
                    _assignments select _thirdIndex
                );
            };

            if (_actualPTT isNotEqualTo _desiredPTT) then {
                private _setResult = [
                    _desiredPTT
                ] call acre_api_fnc_setMultiPushToTalkAssignment;

                if (isNil "_setResult") then {
                    _setResult = false;
                };

                if (_setResult isEqualTo true) then {
                    missionNamespace setVariable [
                        "UKSF_PRC163_multiPTTSignature",
                        str [
                            _availableRadios,
                            _desiredPTT
                        ]
                    ];
                };
            } else {
                missionNamespace setVariable [
                    "UKSF_PRC163_multiPTTSignature",
                    str [
                        _availableRadios,
                        _actualPTT
                    ]
                ];
            };
        } else {
            missionNamespace setVariable [
                "UKSF_PRC163_multiPTTSignature",
                str [
                    _availableRadios,
                    _actualPTT
                ]
            ];
        };
    };

    if (
        _radios isNotEqualTo [] &&
        {
            !(missionNamespace getVariable [
                "UKSF_PRC163_batteryLoadRequested",
                false
            ])
        }
    ) then {
        missionNamespace setVariable [
            "UKSF_PRC163_batteryLoadRequested",
            true
        ];

        ["loadSent"] call (localNamespace getVariable ["UKSF_PRC163_diagCount",{}]);
        [player] remoteExecCall [
            "UKSF_PRC163_fnc_serverLoadBatteryRecords",
            2
        ];
    };

    private _lastLoad = missionNamespace getVariable [
        "UKSF_PRC163_lastBatteryLoad",
        [[],false]
    ];

    private _loadedRecords = _lastLoad param [0,[],[[]]];

    {
        private _radioId = toLower _x;

        private _initialized = [
            _radioId,
            "getState",
            "prc163Initialized"
        ] call acre_sys_data_fnc_dataEvent;

        if (
            isNil "_initialized" ||
            {!_initialized}
        ) then {
            [_radioId] call UKSF_PRC163_fnc_initializeState;
        };

        private _batteryInitialized = [
            _radioId,
            "getState",
            "prc163BatteryInitialized"
        ] call acre_sys_data_fnc_dataEvent;

        if (
            isNil "_batteryInitialized" ||
            {!_batteryInitialized}
        ) then {
            [
                _radioId,
                []
            ] call UKSF_PRC163_fnc_initializeBatteryState;

            private _slot = [
                _radioId
            ] call UKSF_PRC163_fnc_getBatterySlot;

            private _recordIndex = _loadedRecords findIf {
                (_x param [0,-1,[0]]) isEqualTo _slot
            };

            if (_recordIndex >= 0) then {
                private _record = _loadedRecords select _recordIndex;

                [
                    _radioId,
                    [
                        _record param [1,1,[0]],
                        _record param [2,"",[""]],
                        _record param [3,1,[0]],
                        _record param [4,1,[0]]
                    ]
                ] call UKSF_PRC163_fnc_initializeBatteryState;
            };
        };

        private _lastDrain = _drainTimes get _radioId;

        if (isNil "_lastDrain") then {
            _lastDrain = _now;
            _drainTimes set [_radioId,_now];
        };

        private _elapsedSinceDrain = (_now - _lastDrain) max 0;

        if (_elapsedSinceDrain >= 5) then {
            private _elapsed = _elapsedSinceDrain min 5;
            _drainTimes set [_radioId,_lastDrain + _elapsed];

            [
                _radioId,
                _elapsed
            ] call UKSF_PRC163_fnc_drainBattery;
        };

        private _parts = _radioId splitString "_";

        private _number = parseNumber (
            _parts select ((count _parts) - 1)
        );

        if (
            _number > 0 &&
            {(_number mod 2) isEqualTo 1}
        ) then {
            private _radioB = format [
                "acre_prc163_id_%1",
                _number + 1
            ];

            if (_radioB in _radios) then {
                private _pairRadios = [
                    _radioId,
                    _radioB
                ];

                private _hasBattery = [
                    _radioId
                ] call UKSF_PRC163_fnc_hasUsableBattery;

                private _poweredIndex = _pairRadios findIf {
                    private _powerState = [
                        _x,
                        "getOnOffState"
                    ] call acre_sys_data_fnc_dataEvent;

                    _powerState isEqualTo 1 ||
                    {_powerState isEqualTo true}
                };

                if (!_hasBattery) then {
                    if (_poweredIndex >= 0) then {
                        private _rememberedPTT = toLower (
                            missionNamespace getVariable [
                                "UKSF_PRC163_pttRadio",
                                ""
                            ]
                        );

                        private _pttIndex = _pairRadios findIf {
                            private _pttDown = [
                                _x,
                                "getState",
                                "prc163PTTDown"
                            ] call acre_sys_data_fnc_dataEvent;

                            _pttDown isEqualTo 1
                        };

                        if (
                            _rememberedPTT in _pairRadios ||
                            {_pttIndex >= 0}
                        ) then {
                            private _releaseRadio = if (
                                _rememberedPTT in _pairRadios
                            ) then {
                                _rememberedPTT
                            } else {
                                _pairRadios select _pttIndex
                            };

                            [
                                _releaseRadio
                            ] call UKSF_PRC163_fnc_handlePTTUp;
                        };

                        {
                            [
                                _x,
                                "setOnOffState",
                                0
                            ] call acre_sys_data_fnc_dataEvent;

                            [
                                _x,
                                "setState",
                                ["prc163PTTDown",0]
                            ] call acre_sys_data_fnc_dataEvent;

                            [
                                _x,
                                "setState",
                                ["prc163ReceivingA",0]
                            ] call acre_sys_data_fnc_dataEvent;

                            [
                                _x,
                                "setState",
                                ["prc163ReceivingB",0]
                            ] call acre_sys_data_fnc_dataEvent;

                            [
                                _x,
                                "setState",
                                ["prc163TransmittingA",0]
                            ] call acre_sys_data_fnc_dataEvent;

                            [
                                _x,
                                "setState",
                                ["prc163TransmittingB",0]
                            ] call acre_sys_data_fnc_dataEvent;
                        } forEach _pairRadios;

                        private _warnedIndex = _pairRadios findIf {
                            private _warned = [
                                _x,
                                "getState",
                                "prc163BatteryShutdownWarned"
                            ] call acre_sys_data_fnc_dataEvent;

                            _warned isEqualTo 1
                        };

                        if (_warnedIndex < 0) then {
                            private _slot = [
                                _radioId,
                                player
                            ] call UKSF_PRC163_fnc_getBatterySlot;

                            private _slotText = if (_slot > 0) then {
                                str _slot
                            } else {
                                "?"
                            };

                            [
                                format [
                                    "<t align='center'>AN/PRC-163 %1<br/><t size='0.85'>BATTERY DEPLETED - RADIO OFF</t></t>",
                                    _slotText
                                ],
                                1.5,
                                player,
                                10
                            ] call UKSF_PRC163_fnc_notifyStatus;
                        };

                        {
                            [
                                _x,
                                "setState",
                                ["prc163BatteryShutdownWarned",1]
                            ] call acre_sys_data_fnc_dataEvent;
                        } forEach _pairRadios;

                        [
                            false
                        ] call UKSF_PRC163_fnc_saveBatteryRecords;
                    };
                };
            };
        };
    } forEach _radios;

    private _radioEntries = _radios apply {
        private _id = toLower _x;
        private _parts = _id splitString "_";

        private _number = parseNumber (
            _parts select ((count _parts) - 1)
        );

        [_number,_id]
    };

    _radioEntries sort true;

    {
        _x params [
            "_numberA",
            "_radioA"
        ];

        if ((_numberA mod 2) isEqualTo 1) then {
            private _radioBIndex = _radioEntries findIf {
                (_x select 0) isEqualTo (_numberA + 1)
            };

            if (_radioBIndex >= 0) then {
                private _radioB = (
                    _radioEntries select _radioBIndex
                ) select 1;

                private _channelA = [
                    _radioA,
                    "getState",
                    "prc163ChannelA"
                ] call acre_sys_data_fnc_dataEvent;

                private _channelB = [
                    _radioA,
                    "getState",
                    "prc163ChannelB"
                ] call acre_sys_data_fnc_dataEvent;

                private _selectedLine = [
                    _radioA,
                    "getState",
                    "prc163SelectedLine"
                ] call acre_sys_data_fnc_dataEvent;

                if !(_selectedLine in [0,1]) then {
                    _selectedLine = 0;
                };

                private _pairPTTDown = (
                    [
                        _radioA,
                        "getState",
                        "prc163PTTDown"
                    ] call acre_sys_data_fnc_dataEvent
                ) isEqualTo 1;

                private _corePTTDown = missionNamespace getVariable ["acre_sys_core_pttKeyDown",false];
                private _broadcastPair = toLower (missionNamespace getVariable ["ACRE_BROADCASTING_RADIOID",""]);
                private _rememberedPair = toLower (missionNamespace getVariable ["UKSF_PRC163_pttRadio",""]);
                if (
                    !_corePTTDown &&
                    {_pairPTTDown || {_broadcastPair in [_radioA,_radioB]} || {_rememberedPair in [_radioA,_radioB]}}
                ) then {
                    [_radioA,player,false,_radioB] call UKSF_PRC163_fnc_normalizePairState;
                    _pairPTTDown = false;
                };

                if (!_pairPTTDown) then {
                    if (
                        _channelA isEqualType 0 &&
                        {_channelA >= 0}
                    ) then {
                        [_radioA,_channelA] call _setCurrentChannelIfChanged;
                    };

                    if (
                        _channelB isEqualType 0 &&
                        {_channelB >= 0}
                    ) then {
                        [_radioB,_channelB] call _setCurrentChannelIfChanged;
                    };

                    private _currentPairRadio = toLower (
                        [] call acre_api_fnc_getCurrentRadio
                    );

                    if (_currentPairRadio isEqualTo _radioB) then {
                        [
                            _radioA
                        ] call acre_api_fnc_setCurrentRadio;
                    };
                };

                {
                    [
                        _x,
                        "prc163SelectedLine",
                        _selectedLine
                    ] call _setStateIfChanged;
                } forEach [
                    _radioA,
                    _radioB
                ];
            };
        };
    } forEach _radioEntries;

    missionNamespace setVariable [
        "UKSF_PRC163_batteryDrainTimes",
        _drainTimes
    ];
},1,"battery"] call _registerTick;

[{
    if (isNull player) exitWith {};

    private _loadRequested = missionNamespace getVariable [
        "UKSF_PRC163_batteryLoadRequested",
        false
    ];

    if (!_loadRequested) exitWith {};

    [
        false
    ] call UKSF_PRC163_fnc_saveBatteryRecords;
},60,"autosave"] call _registerTick;

addMissionEventHandler [
    "MPEnded",
    {
        if (
            hasInterface &&
            {!isNull player}
        ) then {
            [
                true
            ] call UKSF_PRC163_fnc_saveBatteryRecords;
        };
    }
];
