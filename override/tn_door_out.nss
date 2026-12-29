// The door of the back room, which leads to the cantina of the Lower City.
#include "tn_inc_ring"

void main()
{
    if (Num(TN_ROUND) == 0) StartNewModule("tar_m03ae", "tar03_wppartya");
}
