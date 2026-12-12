class CfgVehicles
{
    class Man;
    class CAManBase: Man
    {
        class ACE_SelfActions
        {
            class ACRE_Interact
            {
                insertChildren = "_this call UKSF_PRC163_fnc_getInteractionChildren";
            };
        };
    };

    /*
        V2 RT2 carrier.

        This is NOT a second inventory radio and NOT an ACRE rack. It is one
        invisible WeaponHolder-derived object per client, used only so ACRE's
        normal server unique-ID tracker can rediscover the RT2 radio IDs.

        The carrier reports its antenna position/direction from the associated
        acre_player, so RT2 uses the PRC-163's own antenna component at the same
        body-relative position as a handheld radio.
    */
    class ReammoBox_F;
    class UKSF_PRC163_RT2Carrier: ReammoBox_F
    {
        author = "UKSF Surplus";
        scope = 1;
        scopeCurator = 0;
        displayName = "";
        model = "";
        maximumLoad = 10000;
        acre_antennaPosFnc = "UKSF_PRC163_fnc_getCarrierAntennaPos";
        acre_antennaDirFnc = "UKSF_PRC163_fnc_getCarrierAntennaDir";
    };

    class Item_Base_F;
    class UKSF_PRC163_World: Item_Base_F
    {
        author = "UKSF Surplus";
        scope = 2;
        scopeCurator = 2;
        displayName = "AN/PRC-163";
        model = "\UKSF_PRC163\data\prc163.p3d";
        editorCategory = "EdCat_Things";
        editorSubcategory = "EdSubcat_InventoryItems";
        vehicleClass = "Items";
        class TransportItems
        {
            class _xx_ACRE_PRC163
            {
                name = "ACRE_PRC163";
                count = 1;
            };
        };
    };

    class UKSF_PRC163_Battery_World: Item_Base_F
    {
        author = "UKSF Surplus";
        scope = 2;
        scopeCurator = 2;
        displayName = "AN/PRC-163 Battery";
        model = "\UKSF_PRC163\data\battery.p3d";
        editorCategory = "EdCat_Things";
        editorSubcategory = "EdSubcat_InventoryItems";
        vehicleClass = "Items";
        class TransportItems
        {
            class _xx_UKSF_PRC163_Battery
            {
                name = "UKSF_PRC163_Battery";
                count = 1;
            };
        };
    };
};
