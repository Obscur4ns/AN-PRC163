if (
    isNil "UKSF_PRC163_carrierRadioIdEH"
) then {
    UKSF_PRC163_carrierRadioIdEH = [
        "UKSF_PRC163_carrierRadioIdReturned",
        {
            _this call UKSF_PRC163_fnc_handleCarrierRadioId
        }
    ] call CBA_fnc_addEventHandler;
};

if (
    isServer &&
    {isNil "UKSF_PRC163_carrierDisconnectEH"}
) then {
    UKSF_PRC163_carrierDisconnectEH = addMissionEventHandler [
        "HandleDisconnect",
        {
            params [
                "_unit",
                "_id",
                "_uid",
                "_name"
            ];

            {
                if (
                    (
                        _x getVariable [
                            "UKSF_PRC163_carrierUID",
                            ""
                        ]
                    ) isEqualTo _uid
                ) then {
                    ["carrierDelete"] call (localNamespace getVariable ["UKSF_PRC163_diagCount",{}]);
                    deleteVehicle _x;
                };
            } forEach (
                allMissionObjects "UKSF_PRC163_RT2Carrier"
            );

            false
        }
    ];
};

true
