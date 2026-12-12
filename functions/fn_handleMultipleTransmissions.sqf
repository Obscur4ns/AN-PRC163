/*
    Compatibility wrapper retained for callers compiled against this function.

    CfgAcreRadios now points handleMultipleTransmissions directly at ACRE's
    native PRC-152 handler. Native scratch state (receivingSignal,
    currentTransmissions, etc.) is consumed by the PRC-163 HMI/battery code.
*/
_this call acre_sys_prc152_fnc_handleMultipleTransmissions
