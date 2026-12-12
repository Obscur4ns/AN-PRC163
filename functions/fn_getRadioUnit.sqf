/*
    Radio ownership follows ACRE's active unit, including Zeus remote control.
    Account/profile persistence may still deliberately use `player` elsewhere.
*/
private _unit = objNull;

if !(isNil "acre_player") then {
    _unit = acre_player;
};

if (isNull _unit) then {
    _unit = player;
};

_unit
