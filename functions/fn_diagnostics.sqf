/*
    Local mission instrumentation. Start once on each machine being measured.
    Report and stop flush the current window to that machine's RPT.
*/
if (isRemoteExecuted) exitWith {false};
params [["_action","",[""]]];

private _handle = localNamespace getVariable ["UKSF_PRC163_diagHandle",-1];
if (_action isEqualTo "start") exitWith {
    if (_handle >= 0) exitWith {true};

    // CBA can run the first tick immediately. A manual report also starts a new window.
    private _newHandle = [{
        private _since = localNamespace getVariable "UKSF_PRC163_diagSince";
        if (!isNil "_since" && {diag_tickTime - _since >= 60}) then {
            ["report"] call UKSF_PRC163_fnc_diagnostics;
        };
    },1] call CBA_fnc_addPerFrameHandler;
    if (_newHandle < 0) exitWith {false};

    localNamespace setVariable ["UKSF_PRC163_diagHandle",_newHandle];
    localNamespace setVariable ["UKSF_PRC163_diagSince",diag_tickTime];
    localNamespace setVariable ["UKSF_PRC163_diagEvents",createHashMap];
    localNamespace setVariable ["UKSF_PRC163_diagTimers",createHashMap];
    localNamespace setVariable ["UKSF_PRC163_diagCount",{
        params ["_event"];
        private _events = localNamespace getVariable "UKSF_PRC163_diagEvents";
        _events set [_event,(_events getOrDefault [_event,0]) + 1];
    }];
    localNamespace setVariable ["UKSF_PRC163_diagTime",{
        params ["_metric","_elapsed"];
        private _ms = _elapsed * 1000;
        private _timers = localNamespace getVariable "UKSF_PRC163_diagTimers";
        private _row = _timers get _metric;
        if (isNil "_row") then {
            _row = [0,0,0,[0,0,0,0,0,0,0,0,0,0]];
            _timers set [_metric,_row];
        };
        _row set [0,(_row select 0) + 1];
        _row set [1,(_row select 1) + _ms];
        _row set [2,(_row select 2) max _ms];
        // Disjoint millisecond buckets. The final bucket holds all overflow.
        private _bucket = [0,0.1,0.25,0.5,1,2,4,8,16] findIf {_ms <= _x};
        if (_bucket < 0) then {_bucket = 9};
        private _bins = _row select 3;
        _bins set [_bucket,(_bins select _bucket) + 1];
    }];
    diag_log "[PRC163 DIAG] started";
    true
};

if (_handle < 0 || {!(_action in ["report","stop"])}) exitWith {false};
private _now = diag_tickTime;
private _seconds = _now - (localNamespace getVariable "UKSF_PRC163_diagSince");
private _events = localNamespace getVariable "UKSF_PRC163_diagEvents";
private _timers = localNamespace getVariable "UKSF_PRC163_diagTimers";
localNamespace setVariable ["UKSF_PRC163_diagSince",_now];
localNamespace setVariable ["UKSF_PRC163_diagEvents",createHashMap];
localNamespace setVariable ["UKSF_PRC163_diagTimers",createHashMap];

diag_log format [
    "[PRC163 DIAG] t=%1 seconds=%2 server=%3 interface=%4 events=%5",
    _now,_seconds,isServer,hasInterface,_events
];
{
    _y params ["_calls","_total","_peak","_bins"];
    diag_log format [
        "[PRC163 DIAG] t=%1 task=%2 calls=%3 totalMs=%4 maxMs=%5 bins=%6",
        _now,_x,_calls,_total,_peak,_bins
    ];
} forEach _timers;

if (hasInterface) then {
    private _carrier = missionNamespace getVariable ["UKSF_PRC163_carrier",objNull];
    private _cargo = 0;
    if (!isNull _carrier) then {
        {_cargo = _cargo + _x} forEach ((getItemCargo _carrier) select 1);
    };
    diag_log format [
        "[PRC163 DIAG] t=%1 carrier=%2 cargo=%3 pool=%4 pairs=%5 pending=%6 display=%7 guiHandle=%8",
        _now,!isNull _carrier,_cargo,
        count (missionNamespace getVariable ["UKSF_PRC163_companionPool",[]]),
        count (missionNamespace getVariable ["UKSF_PRC163_endpointMap",createHashMap]),
        missionNamespace getVariable ["UKSF_PRC163_companionRequestPending",false],
        !isNull (findDisplay 16300),
        (uiNamespace getVariable ["UKSF_PRC163_topStatusPFH",-1]) >= 0
    ];
};
if (isServer) then {
    diag_log format [
        "[PRC163 DIAG] t=%1 carriers=%2",
        _now,count (allMissionObjects "UKSF_PRC163_RT2Carrier")
    ];
};

if (_action isEqualTo "stop") then {
    [_handle] call CBA_fnc_removePerFrameHandler;
    {
        localNamespace setVariable ["UKSF_PRC163_diag" + _x,nil];
    } forEach ["Handle","Since","Events","Timers","Count","Time"];
    diag_log "[PRC163 DIAG] stopped";
};
true
