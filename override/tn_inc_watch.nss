#include "tn_inc_ring"

// The fights that the player only watches. Sira Dol takes the bets, and the
// global numbers TN_SIRA_12 to TN_SIRA_21 keep the fight that she made
// up. A side is one group of one kind, or a boss.
//   12, 13 the group of red and of blue, the kind times 8 plus how many, or 0
//   14, 15 the boss of red and of blue, or 0
//   16, 17 what a bet on red and on blue pays, in tenths of the bet
//   18 the side that the player bet on, 0 for none
//   19 the bet, in steps of 10 credits
//   20 how the last fight ended: 1 the bet won, 2 it lost, 3 nobody won,
//      4 there was no bet, 5 the player got into it
//   21 how many heartbeats the fight has taken
int TZ_GROUP = 11;
int TZ_BOSS = 13;
int TZ_ODDS = 15;
int TZ_SIDE = 18;
int TZ_BET = 19;
int TZ_LAST = 20;
int TZ_BEATS = 21;

int TZ_RED = 1;
int TZ_BLUE = 2;

object Sira()
{
    return GetObjectByTag("tn_sira");
}

int Card(int nIndex)
{
    return GetGlobalNumber("TN_SIRA_" + IntToString(nIndex));
}

void SetCard(int nIndex, int nValue)
{
    SetGlobalNumber("TN_SIRA_" + IntToString(nIndex), nValue);
}

// How strong a fighter is against the others, as ten times the logarithm of the
// odds. It comes from 112 test fights in kjk's Jedi Academy combat.
int KindStrength(int nKind)
{
    switch (nKind)
    {
        case 1: return -19;
        case 2: return -22;
        case 3: return -2;
        case 4: return -4;
        case 5: return -14;
        case 6: return -28;
        case 7: return -18;
        case 8: return 10;
        case 9: return -29;
        case 10: return 0;
        case 11: return -32;
        case 12: return -6;
        case 13: return 18;
        case 14: return -1;
    }
    return 0;
}

int BossStrength(int nBoss)
{
    switch (nBoss)
    {
        case 1: return 41;
        case 2: return 21;
        case 3: return 24;
        case 4: return 9;
        case 5: return 36;
        case 6: return 15;
    }
    return 0;
}

int SideStrength(int nGroup, int nBoss)
{
    if (nBoss > 0) return BossStrength(nBoss);
    int nStrength = KindStrength(nGroup / 8);
    if (nGroup % 8 == 2) nStrength += 24;
    if (nGroup % 8 == 3) nStrength += 44;
    return nStrength;
}

string SideName(int nSide)
{
    if (Card(TZ_BOSS + nSide) > 0) return BossName(Card(TZ_BOSS + nSide));
    return GroupName(Card(TZ_GROUP + nSide));
}

// What a bet pays, in tenths, when the chance to win is nChance in 100. Sira
// keeps eight percent.
int Odds(int nChance)
{
    return (920 + nChance / 2) / nChance;
}

string OddsText(int nOdds)
{
    if (nOdds % 10 == 0) return IntToString(nOdds / 10);
    return IntToString(nOdds / 10) + "." + IntToString(nOdds % 10);
}

// Makes up a fight. No side has less than about a chance of 1 in 4.
void MakeMatch()
{
    int nRed;
    int nBlue;
    int nRedBoss;
    int nBlueBoss;
    int nEdge = 100;
    int nTry = 0;
    while (nTry < 200 && (nEdge < -11 || nEdge > 11))
    {
        nTry++;
        nRedBoss = 0;
        nBlueBoss = 0;
        nRed = (Random(TW_KINDS) + 1) * 8 + Random(3) + 1;
        nBlue = (Random(TW_KINDS) + 1) * 8 + Random(3) + 1;
        if (Random(4) == 0) nRedBoss = Random(TW_BOSSES) + 1;
        if (Random(4) == 0) nBlueBoss = Random(TW_BOSSES) + 1;
        if (nRedBoss > 0) nRed = 0;
        if (nBlueBoss > 0) nBlue = 0;
        nEdge = SideStrength(nRed, nRedBoss) - SideStrength(nBlue, nBlueBoss);
        // The two sides are never the same, so that everybody can tell them apart.
        if (nRed / 8 == nBlue / 8 && nRedBoss == nBlueBoss) nEdge = 100;
        // No Gamorreans: in kjk's Classic combat they do no damage with an axe.
        if (nRed / 8 == 3 || nBlue / 8 == 3) nEdge = 100;
    }
    if (nEdge < -11 || nEdge > 11)
    {
        nRed = 65;
        nBlue = 105;
        nRedBoss = 0;
        nBlueBoss = 0;
        nEdge = SideStrength(nRed, 0) - SideStrength(nBlue, 0);
    }
    int nChance = 50 + nEdge * 23 / 10;
    SetCard(TZ_GROUP + TZ_RED, nRed);
    SetCard(TZ_GROUP + TZ_BLUE, nBlue);
    SetCard(TZ_BOSS + TZ_RED, nRedBoss);
    SetCard(TZ_BOSS + TZ_BLUE, nBlueBoss);
    SetCard(TZ_ODDS + TZ_RED, Odds(nChance));
    SetCard(TZ_ODDS + TZ_BLUE, Odds(100 - nChance));
    SetCard(TZ_SIDE, 0);
    SetCard(TZ_BET, 0);
    SetCustomToken(1503, SideName(TZ_RED));
    SetCustomToken(1504, SideName(TZ_BLUE));
    SetCustomToken(1505, OddsText(Card(TZ_ODDS + TZ_RED)));
    SetCustomToken(1506, OddsText(Card(TZ_ODDS + TZ_BLUE)));
}

// Boolean 6 says that a fighter is red, and boolean 7 that it is blue.
int IsOn(object oFoe, int nSide)
{
    return GetLocalBoolean(oFoe, 5 + nSide);
}

int LivingOn(int nSide)
{
    int nLiving = 0;
    int i = 0;
    object oFoe = GetObjectByTag("tn_foe", i);
    while (GetIsObjectValid(oFoe))
    {
        if (IsOn(oFoe, nSide) && !GetLocalBoolean(oFoe, 5)) nLiving++;
        i++;
        oFoe = GetObjectByTag("tn_foe", i);
    }
    return nLiving;
}

location Corner(int nSide, int nSpot)
{
    if (nSide == TZ_RED)
    {
        switch (nSpot)
        {
            case 0: return Location(Vector(190.50, 100.00, 0.00), 0.0);
            case 1: return Location(Vector(191.30, 97.00, 0.00), 0.0);
            case 2: return Location(Vector(191.30, 103.00, 0.00), 0.0);
        }
    }
    switch (nSpot)
    {
        case 0: return Location(Vector(208.90, 100.00, 0.00), 180.0);
        case 1: return Location(Vector(208.10, 97.00, 0.00), 180.0);
        case 2: return Location(Vector(208.10, 103.00, 0.00), 180.0);
    }
    return Location(Vector(208.90, 100.00, 0.00), 180.0);
}

// Whether everybody on a side shoots.
int Shoots(int nSide)
{
    int nBoss = Card(TZ_BOSS + nSide);
    if (nBoss > 0) return nBoss == 3 || nBoss == 6;
    switch (Card(TZ_GROUP + nSide) / 8)
    {
        case 1: return TRUE;
        case 5: return TRUE;
        case 14: return TRUE;
    }
    return FALSE;
}

void Triple(object oFoe)
{
    ApplyEffectToObject(DURATION_TYPE_PERMANENT, EffectTemporaryHitpoints(GetMaxHitPoints(oFoe) * 2), oFoe);
}

void PutFighter(string sTemplate, int nSide, int nSpot)
{
    object oFoe = CreateObject(OBJECT_TYPE_CREATURE, sTemplate, Corner(nSide, nSpot));
    SetLocalBoolean(oFoe, 5 + nSide, TRUE);
    DelayCommand(0.1, Toughen(oFoe, 100));
    // Three times the health, so that there is something to watch. Two sides that
    // only shoot miss often enough without it.
    if (!Shoots(TZ_RED) || !Shoots(TZ_BLUE)) DelayCommand(0.3, Triple(oFoe));
}

void PutSide(int nSide)
{
    if (Card(TZ_BOSS + nSide) > 0)
    {
        PutFighter(BossTemplate(Card(TZ_BOSS + nSide)), nSide, 0);
        return;
    }
    int nGroup = Card(TZ_GROUP + nSide);
    int i;
    for (i = 0; i < nGroup % 8; i++)
    {
        PutFighter(KindTemplate(nGroup / 8), nSide, i);
    }
}

object NearestRival(object oFoe, int nSide)
{
    object oNearest = OBJECT_INVALID;
    float fNearest = 1000.0;
    int i = 0;
    object oOther = GetObjectByTag("tn_foe", i);
    while (GetIsObjectValid(oOther))
    {
        if (IsOn(oOther, 3 - nSide) && !GetLocalBoolean(oOther, 5))
        {
            float fFar = GetDistanceBetween(oFoe, oOther);
            if (fFar < fNearest)
            {
                fNearest = fFar;
                oNearest = oOther;
            }
        }
        i++;
        oOther = GetObjectByTag("tn_foe", i);
    }
    return oNearest;
}

// Sends everybody at the nearest fighter of the other side. The two gizka
// factions hate each other, and they leave everybody else alone.
void RouseSides()
{
    int i = 0;
    object oFoe = GetObjectByTag("tn_foe", i);
    while (GetIsObjectValid(oFoe))
    {
        if (!GetLocalBoolean(oFoe, 5))
        {
            int nSide = TZ_RED;
            int nFaction = STANDARD_FACTION_GIZKA_1;
            if (IsOn(oFoe, TZ_BLUE))
            {
                nSide = TZ_BLUE;
                nFaction = STANDARD_FACTION_GIZKA_2;
            }
            if (GetStandardFaction(oFoe) != nFaction) ChangeToStandardFaction(oFoe, nFaction);
            object oRival = NearestRival(oFoe, nSide);
            if (GetIsObjectValid(oRival)) AssignCommand(oFoe, ActionAttack(oRival));
        }
        i++;
        oFoe = GetObjectByTag("tn_foe", i);
    }
}

// A fight that takes too long gets rougher: everybody hits better and harder.
void Rougher()
{
    int i = 0;
    object oFoe = GetObjectByTag("tn_foe", i);
    while (GetIsObjectValid(oFoe))
    {
        if (!GetLocalBoolean(oFoe, 5))
        {
            ApplyEffectToObject(DURATION_TYPE_PERMANENT, EffectAttackIncrease(4), oFoe);
            ApplyEffectToObject(DURATION_TYPE_PERMANENT, EffectDamageIncrease(DAMAGE_BONUS_4), oFoe);
        }
        i++;
        oFoe = GetObjectByTag("tn_foe", i);
    }
}

void Celebrate()
{
    int i = 0;
    object oFoe = GetObjectByTag("tn_foe", i);
    while (GetIsObjectValid(oFoe))
    {
        if (!GetLocalBoolean(oFoe, 5))
        {
            ChangeToStandardFaction(oFoe, STANDARD_FACTION_NEUTRAL);
            AssignCommand(oFoe, ClearAllActions());
            AssignCommand(oFoe, ActionPlayAnimation(ANIMATION_FIREFORGET_VICTORY1));
        }
        i++;
        oFoe = GetObjectByTag("tn_foe", i);
    }
}

// The fight is over. nResult is the side that won, 3 when nobody did, or 5 when
// the player got into it.
void EndWatch(int nResult)
{
    if (Num(TN_ROUND) != TN_WATCH) return;
    SetNum(TN_ROUND, 0);
    SetNum(TN_CHEER, 3);
    int nSide = Card(TZ_SIDE);
    int nBet = Card(TZ_BET) * 10;
    int nLast = 4;
    if (nResult == 5)
    {
        nLast = 5;
    }
    else if (nBet > 0)
    {
        nLast = 2;
        if (nResult == nSide)
        {
            nLast = 1;
            GiveGoldToCreature(GetFirstPC(), nBet / 10 * Card(TZ_ODDS + nSide));
        }
        if (nResult == 3)
        {
            nLast = 3;
            GiveGoldToCreature(GetFirstPC(), nBet);
        }
    }
    SetCard(TZ_LAST, nLast);
    SetCard(TZ_SIDE, 0);
    SetCard(TZ_BET, 0);
    Gong();
    Roar();
    Celebrate();
    AssignCommand(Sira(), DelayCommand(7.0, GoHome()));
}

void Judge()
{
    if (Num(TN_ROUND) != TN_WATCH) return;
    int nRed = LivingOn(TZ_RED);
    int nBlue = LivingOn(TZ_BLUE);
    if (nRed > 0 && nBlue > 0) return;
    if (nRed > 0) EndWatch(TZ_RED);
    else if (nBlue > 0) EndWatch(TZ_BLUE);
    else EndWatch(3);
}

// Somebody died in a fight that the player watches.
void WatchDeath(object oKiller)
{
    if (GetIsObjectValid(oKiller) && IsObjectPartyMember(oKiller))
    {
        EndWatch(5);
        return;
    }
    Roar();
    AssignCommand(Sira(), DelayCommand(0.7, Judge()));
}

// Every six seconds of a fight that the player watches.
void WatchBeat()
{
    if (Num(TN_RUNG) == 0) return;
    if (FromMiddle(GetFirstPC()) < 13.0)
    {
        EndWatch(5);
        return;
    }
    SetCard(TZ_BEATS, Card(TZ_BEATS) + 1);
    if (Card(TZ_BEATS) > 30)
    {
        EndWatch(3);
        return;
    }
    if (Card(TZ_BEATS) % 5 == 0) Rougher();
    RouseSides();
    if (Random(2) == 0) Roar();
    Judge();
}

void BeginWatch()
{
    ClearRing();
    PlaceParty(2);
    Crowd(TRUE);
    SetNum(TN_ROUND, TN_WATCH);
    SetNum(TN_RUNG, 0);
    SetCard(TZ_BEATS, 0);
    SetCard(TZ_LAST, 0);
    PutSide(TZ_RED);
    PutSide(TZ_BLUE);
}

void RingWatch()
{
    if (Num(TN_ROUND) != TN_WATCH) return;
    SetNum(TN_RUNG, 1);
    Gong();
    Roar();
    RouseSides();
}

void PickSide(int nSide)
{
    SetCard(TZ_SIDE, nSide);
    SetCard(TZ_BET, 0);
}

// The bet goes into the ring, and the fight begins.
void StartWatch()
{
    int nBet = Card(TZ_BET) * 10;
    if (nBet > GetGold(GetFirstPC())) nBet = 0;
    if (nBet > 0) TakeGoldFromCreature(nBet, GetFirstPC(), TRUE);
    else SetCard(TZ_SIDE, 0);
    SetCard(TZ_BET, nBet / 10);
    NoClicksFor(3.5);
    SetGlobalFadeOut(0.0, 0.6);
    DelayCommand(1.0, BeginWatch());
    DelayCommand(1.8, SetGlobalFadeIn(0.0, 0.8));
    DelayCommand(3.4, RingWatch());
}
