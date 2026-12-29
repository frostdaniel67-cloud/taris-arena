// OnDeath of everybody who fights in the ring. The next wave comes when at most
// one fighter is left, and the round ends when nobody is left.
#include "tn_inc_watch"

void main()
{
    SetLocalBoolean(OBJECT_SELF, 5, TRUE);
    int nRound = Num(TN_ROUND);
    if (nRound == TN_WATCH)
    {
        WatchDeath(GetLastKiller());
    }
    else if (nRound > 0)
    {
        int nLeft = Living();
        if (Num(TN_WAVE) < WavesIn(nRound))
        {
            if (nLeft <= 1) NextWave();
        }
        else if (nLeft == 0)
        {
            AssignCommand(Kessik(), DelayCommand(1.5, Win()));
        }
        else if (Random(2) == 0)
        {
            Roar();
        }
    }
    ExecuteScript("k_def_death01", OBJECT_SELF);
}
