params [
    ["_radioId","",[""]],
    ["_unit",objNull,[objNull]]
];

private _radioUnit = [] call UKSF_PRC163_fnc_getRadioUnit;

if (
    isNull _unit ||
    {_unit isEqualTo player}
) then {
    _unit = _radioUnit;
};

if (isNull _unit) exitWith {-1};

private _prefix = "acre_prc163_id_";
_radioId = toLower _radioId;

if (_radioId isEqualTo "") then {
    _radioId = toLower (
        [] call UKSF_PRC163_fnc_getTargetRadio
    );
};

if (
    _radioId isEqualTo "" ||
    {_radioId find _prefix != 0}
) exitWith {-1};

private _radios = (
    [_unit] call acre_sys_core_fnc_getGear
) apply {
    toLower _x
};

if (
    missionNamespace getVariable [
        "UKSF_PRC163_SingleInstancePilot",
        false
    ]
) then {
    private _visibleEntries = (
        _radios select {
            _x find _prefix isEqualTo 0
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

    _visibleEntries sort true;

    private _primary = "";

    if (_radioId in _radios) then {
        _primary = _radioId;
    } else {
        private _pair = [
            _radioId,
            _unit,
            false
        ] call UKSF_PRC163_fnc_resolvePair;

        _primary = toLower (
            _pair param [
                0,
                "",
                [""]
            ]
        );
    };

    if (_primary isEqualTo "") exitWith {-1};

    private _slotIndex = _visibleEntries findIf {
        (_x select 1) isEqualTo _primary
    };

    if (_slotIndex < 0) exitWith {-1};

    _slotIndex + 1
} else {
    private _number = parseNumber (
        _radioId select [
            count _prefix
        ]
    );

    if (_number < 1) exitWith {-1};

    private _radioANumber = if (
        (_number mod 2) isEqualTo 1
    ) then {
        _number
    } else {
        _number - 1
    };

    private _radioA = format [
        "%1%2",
        _prefix,
        _radioANumber
    ];

    private _radioB = format [
        "%1%2",
        _prefix,
        _radioANumber + 1
    ];

    if (
        !(_radioA in _radios) ||
        {!(_radioB in _radios)}
    ) exitWith {-1};

    ((_radioANumber - 1) / 2) + 1
}
