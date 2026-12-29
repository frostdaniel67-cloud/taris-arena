// What happens when somebody says a line.
#include "tn_inc_watch"

void main()
{
    object oShop = GetObjectByTag("tn_shop");
    if (!GetIsObjectValid(oShop)) oShop = CreateObject(OBJECT_TYPE_STORE, "tn_shop", GetLocation(OBJECT_SELF));
    DelayCommand(0.5, OpenStore(oShop, GetFirstPC()));
}
