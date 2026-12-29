// Runs every six seconds in the back room and in the ring.
#include "tn_inc_watch"

void main()
{
    int nRound = Num(TN_ROUND);
    if (nRound == 0)
    {
        if (Num(TN_CHEER) > 0)
        {
            SetNum(TN_CHEER, Num(TN_CHEER) - 1);
            Roar();
        }
        return;
    }
    if (nRound == TN_WATCH)
    {
        WatchBeat();
        return;
    }
    if (Num(TN_RUNG) == 0) return;
    if (FromMiddle(GetFirstPC()) > 40.0)
    {
        Forfeit();
        return;
    }
    // Nobody may only stand there, and a wave may not get lost.
    RouseAll();
    if (Random(2) == 0) Roar();
    if (Living() == 0)
    {
        if (Num(TN_WAVE) < WavesIn(nRound)) NextWave();
        else Win();
    }
}
