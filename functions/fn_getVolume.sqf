/*
    Runtime audio callback.

    Native PRC-152 volume is already stored independently on each physical
    endpoint by UKSF_PRC163_fnc_setVolume/initializeState. Do not resolve the
    pair or scan inventory from ACRE's speaking loop.
*/
_this call acre_sys_prc152_fnc_getVolume
