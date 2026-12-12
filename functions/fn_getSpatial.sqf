/*
    Runtime audio callback.

    Native ACRE spatialization is already stored independently on each endpoint
    by UKSF_PRC163_fnc_setSpatial/initializeState. Do not resolve the pair from
    ACRE's speaking loop.
*/
_this call acre_sys_prc152_fnc_getSpatial
