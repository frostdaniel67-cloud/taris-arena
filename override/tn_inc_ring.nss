#include "tn_inc_wheel"

// What the scripts of the duel ring share. The global numbers TN_KESSIK_20 to
// TN_KESSIK_25 keep the round that is going on:
//   20 the round, 0 when nobody fights, 9 for a random fight of Teego, 8 for a
//      fight that the player only watches
//   21 the wave
//   22 the bet, in steps of 10 credits      23 how long the crowd still cheers
//   24 1 when the gong has rung             25 1 when the player ran away
int TN_ROUND = 20;
int TN_WAVE = 21;
int TN_BET = 22;
int TN_CHEER = 23;
int TN_RUNG = 24;
int TN_RAN = 25;
int TN_WATCH = 8;
int TN_RANDOM = 9;

object Kessik()
{
    return GetObjectByTag("tn_kessik");
}

int Num(int nIndex)
{
    return GetGlobalNumber("TN_KESSIK_" + IntToString(nIndex));
}

void SetNum(int nIndex, int nValue)
{
    SetGlobalNumber("TN_KESSIK_" + IntToString(nIndex), nValue);
}

int Quest(int nFrom, int nTo)
{
    int nEntry = GetJournalEntry("tn_arena");
    return nEntry >= nFrom && nEntry <= nTo;
}

int Has(int nCredits)
{
    return GetGold(GetFirstPC()) >= nCredits;
}

int WavesIn(int nRound)
{
    if (nRound == TN_RANDOM) return Wheel(TW_WAVES);
    if (nRound == 1) return 2;
    if (nRound == 2) return 3;
    if (nRound == 3) return 2;
    return 1;
}

// How many metres oWho is from the middle of the ring. The wall is at 14, and
// the doorway starts there.
float FromMiddle(object oWho)
{
    return GetDistanceBetweenLocations2D(GetLocation(oWho), Location(Vector(199.70, 100.00, 0.00), 0.0));
}

void Roar()
{
    AssignCommand(GetFirstPC(), PlaySound("cs_duelcheer"));
}

void Gong()
{
    AssignCommand(GetFirstPC(), PlaySound("pl_gong_use"));
}

// The noise of the crowd in the stands.
void Crowd(int bOn)
{
    object oCrowd = GetObjectByTag("tar_duel_crowd");
    if (bOn) SoundObjectPlay(oCrowd);
    else SoundObjectStop(oCrowd);
}

// Turns a fighter against the player. It does not ask GetIsDead, because kjk
// says yes for a creature that a script made in the same moment.
void Rouse(object oFoe)
{
    if (GetIsObjectValid(oFoe) && !GetLocalBoolean(oFoe, 5))
    {
        ChangeToStandardFaction(oFoe, STANDARD_FACTION_HOSTILE_1);
        AssignCommand(oFoe, DelayCommand(0.5, ActionAttack(GetFirstPC())));
    }
}

void RouseAll()
{
    int i = 0;
    object oFoe = GetObjectByTag("tn_foe", i);
    while (GetIsObjectValid(oFoe))
    {
        if (GetStandardFaction(oFoe) != STANDARD_FACTION_HOSTILE_1) Rouse(oFoe);
        i++;
        oFoe = GetObjectByTag("tn_foe", i);
    }
}

// Boolean 5 says that a fighter died. tn_foe_die sets it.
int Living()
{
    int nLiving = 0;
    int i = 0;
    object oFoe = GetObjectByTag("tn_foe", i);
    while (GetIsObjectValid(oFoe))
    {
        if (!GetLocalBoolean(oFoe, 5)) nLiving++;
        i++;
        oFoe = GetObjectByTag("tn_foe", i);
    }
    return nLiving;
}

void ClearRing()
{
    int i = 0;
    object oFoe = GetObjectByTag("tn_foe", i);
    while (GetIsObjectValid(oFoe))
    {
        SetLocalBoolean(oFoe, 5, TRUE);
        AssignCommand(oFoe, SetIsDestroyable(TRUE, FALSE, FALSE));
        DestroyObject(oFoe, 0.1);
        i++;
        oFoe = GetObjectByTag("tn_foe", i);
    }
    // What the dead leave behind has no tag. The screens in the back room have one.
    object oThing = GetFirstObjectInArea(OBJECT_INVALID, OBJECT_TYPE_PLACEABLE);
    while (GetIsObjectValid(oThing))
    {
        if (GetTag(oThing) == "" && FromMiddle(oThing) < 20.0) DestroyObject(oThing, 0.1);
        oThing = GetNextObjectInArea(OBJECT_INVALID, OBJECT_TYPE_PLACEABLE);
    }
}

void SendWave(int nRound, int nWave)
{
    SetNum(TN_WAVE, nWave);
    if (nRound == TN_RANDOM)
    {
        SendWheelWave(nWave);
        return;
    }
    if (nRound == 1 && nWave == 1)
    {
        PutFoe("tn_q_rat", Spot(1));
        PutFoe("tn_q_rat", Spot(2));
        PutFoe("tn_q_ratgun", Spot(3));
        PutFoe("tn_q_ratgun", Spot(4));
    }
    else if (nRound == 1 && nWave == 2)
    {
        PutFoe("tn_q_brakka", Spot(0));
        PutFoe("tn_q_rat", Spot(1));
        PutFoe("tn_q_ratgam", Spot(2));
    }
    else if (nRound == 2 && nWave == 1)
    {
        PutFoe("tn_r_rak", Spot(1));
        PutFoe("tn_r_rak", Spot(2));
        PutFoe("tn_r_rak", Spot(3));
        PutFoe("tn_r_rak", Spot(4));
    }
    else if (nRound == 2 && nWave == 2)
    {
        PutFoe("tn_r_fiend", Spot(1));
        PutFoe("tn_r_fiend", Spot(2));
    }
    else if (nRound == 2 && nWave == 3)
    {
        PutFoe("tn_b_ranc", Spot(0));
    }
    else if (nRound == 3 && nWave == 1)
    {
        PutFoe("tn_r_gam", Spot(1));
        PutFoe("tn_r_gam", Spot(2));
        PutFoe("tn_r_twia", Spot(3));
    }
    else if (nRound == 3 && nWave == 2)
    {
        PutFoe("tn_b_mand", Spot(0));
        PutFoe("tn_b_wook", Spot(1));
        PutFoe("tn_b_tran", Spot(2));
    }
}

void NextWave()
{
    SendWave(Num(TN_ROUND), Num(TN_WAVE) + 1);
    Gong();
    Roar();
    RouseAll();
}

void HealParty()
{
    int i;
    for (i = 0; i < GetPartyMemberCount(); i++)
    {
        object oWho = GetPartyMemberByIndex(i);
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectHeal(GetMaxHitPoints(oWho)), oWho);
        ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectHealForcePoints(GetMaxForcePoints(oWho)), oWho);
    }
}

// Where somebody of the party goes. 1 is the fighting place, 2 is the doorway of
// the ring, and 3 is the back room.
location Place(int nWhere, int nWho)
{
    switch (nWhere * 10 + nWho)
    {
        case 10: return Location(Vector(199.70, 107.50, 0.00), 270.0);
        case 11: return Location(Vector(196.20, 109.30, 0.00), 270.0);
        case 12: return Location(Vector(203.20, 109.30, 0.00), 270.0);
        case 20: return Location(Vector(199.70, 115.00, 0.00), 270.0);
        case 21: return Location(Vector(197.60, 115.60, 0.00), 270.0);
        case 22: return Location(Vector(201.80, 115.60, 0.00), 270.0);
        case 30: return Location(Vector(110.00, 89.50, 0.00), 270.0);
        case 31: return Location(Vector(107.60, 91.00, 0.00), 270.0);
        case 32: return Location(Vector(112.40, 91.00, 0.00), 270.0);
    }
    return Location(Vector(110.00, 89.50, 0.00), 270.0);
}

void PlaceParty(int nWhere)
{
    int i;
    for (i = 0; i < GetPartyMemberCount(); i++)
    {
        AssignCommand(GetPartyMemberByIndex(i), ClearAllActions());
        AssignCommand(GetPartyMemberByIndex(i), JumpToLocation(Place(nWhere, i)));
    }
}

void HomeNow()
{
    if (Num(TN_ROUND) > 0) return;
    ClearRing();
    Crowd(FALSE);
    PlaceParty(3);
}

// Everybody goes back to the back room.
void GoHome()
{
    if (Num(TN_ROUND) > 0 || FromMiddle(GetFirstPC()) > 40.0) return;
    NoClicksFor(2.5);
    SetGlobalFadeOut(0.0, 0.6);
    DelayCommand(1.0, HomeNow());
    DelayCommand(1.8, SetGlobalFadeIn(0.0, 0.8));
}

// The player won the round. Kessik pays for the first win of each round when the
// player talks to him. A later win pays at once.
void Win()
{
    int nRound = Num(TN_ROUND);
    if (nRound == 0) return;
    SetNum(TN_ROUND, 0);
    SetNum(TN_CHEER, 3);
    Gong();
    Roar();
    HealParty();
    if (nRound == TN_RANDOM)
    {
        WinWheel();
        return;
    }
    int nWon = nRound * 20;
    if (GetJournalEntry("tn_arena") < nWon)
    {
        AddJournalQuestEntry("tn_arena", nWon);
    }
    else
    {
        GiveGoldToCreature(GetFirstPC(), nRound * 100);
    }
    if (Num(TN_BET) > 0) GiveGoldToCreature(GetFirstPC(), Num(TN_BET) * 20);
    SetNum(TN_BET, 0);
}

// The player left the ring, so the round and the bet are lost.
void Forfeit()
{
    if (Num(TN_ROUND) == TN_RANDOM)
    {
        SetWheel(TW_STREAK, 0);
        SetWheel(TW_LAST, 2);
    }
    else
    {
        SetNum(TN_BET, 0);
        SetNum(TN_RAN, 1);
    }
    SetNum(TN_ROUND, 0);
    ClearRing();
    Gong();
    GoHome();
}

void Ring()
{
    if (Num(TN_ROUND) == 0) return;
    SetNum(TN_RUNG, 1);
    Gong();
    Roar();
    RouseAll();
}

void Begin(int nRound)
{
    ClearRing();
    PlaceParty(1);
    Crowd(TRUE);
    SetNum(TN_ROUND, nRound);
    SetNum(TN_RUNG, 0);
    SetNum(TN_RAN, 0);
    SendWave(nRound, 1);
}

// The screen goes dark while everybody takes their place.
void Start(int nRound)
{
    NoClicksFor(3.5);
    SetGlobalFadeOut(0.0, 0.6);
    DelayCommand(1.0, Begin(nRound));
    DelayCommand(1.8, SetGlobalFadeIn(0.0, 0.8));
    DelayCommand(3.4, Ring());
}

// The player bets on himself.
void BetOnMe(int nCredits)
{
    TakeGoldFromCreature(nCredits, GetPCSpeaker(), TRUE);
    SetNum(TN_BET, nCredits / 10);
}

void Pay(int nCredits, int nExperience)
{
    GiveGoldToCreature(GetPCSpeaker(), nCredits);
    GiveXPToCreature(GetPCSpeaker(), nExperience);
}
