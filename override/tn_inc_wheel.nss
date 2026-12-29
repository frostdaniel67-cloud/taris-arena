// The random fights of Teego Marr. The global numbers TN_TEEGO_12 to TN_TEEGO_25
// (records/globals.rec.toml) keep the fight that he made up. A global number goes
// up to 127, so a group is one number: the kind of fighter times 8, plus how many
// there are.
//   12 to 15 the first group of each wave     16 to 19 the second group, or 0
//   20 how many waves                         21 the boss of the last wave, or 0
//   22 the pay, in steps of 10 credits        23 how many wins in a row
//   24 how the last fight ended: 1 won, 2 ran away
//   25 how hard it is, 1 to 3
int TW_FIRST = 12;
int TW_SECOND = 16;
int TW_WAVES = 20;
int TW_BOSS = 21;
int TW_PAY = 22;
int TW_STREAK = 23;
int TW_LAST = 24;
int TW_TIER = 25;

int TW_KINDS = 14;
int TW_BOSSES = 6;

int Wheel(int nIndex)
{
    return GetGlobalNumber("TN_TEEGO_" + IntToString(nIndex));
}

void SetWheel(int nIndex, int nValue)
{
    SetGlobalNumber("TN_TEEGO_" + IntToString(nIndex), nValue);
}

string KindTemplate(int nKind)
{
    switch (nKind)
    {
        case 1: return "tn_r_rod";
        case 2: return "tn_r_vulk";
        case 3: return "tn_r_gam";
        case 4: return "tn_r_tran";
        case 5: return "tn_r_dur";
        case 6: return "tn_r_aqua";
        case 7: return "tn_r_twia";
        case 8: return "tn_r_wook";
        case 9: return "tn_r_rak";
        case 10: return "tn_r_fiend";
        case 11: return "tn_r_kath";
        case 12: return "tn_r_kinr";
        case 13: return "tn_r_wraid";
        case 14: return "tn_r_droid";
    }
    return "tn_r_rod";
}

string KindName(int nKind, int nCount)
{
    if (nCount == 1)
    {
        switch (nKind)
        {
            case 1: return "Rodian gunman";
            case 2: return "Vulkar bruiser";
            case 3: return "Gamorrean raider";
            case 4: return "Trandoshan slaver";
            case 5: return "Duros sniper";
            case 6: return "Aqualish thug";
            case 7: return "Twi'lek assassin";
            case 8: return "Wookiee pit fighter";
            case 9: return "rakghoul";
            case 10: return "rakghoul fiend";
            case 11: return "kath hound";
            case 12: return "kinrath";
            case 13: return "wraid";
            case 14: return "war droid";
        }
    }
    switch (nKind)
    {
        case 1: return "Rodian gunmen";
        case 2: return "Vulkar bruisers";
        case 3: return "Gamorrean raiders";
        case 4: return "Trandoshan slavers";
        case 5: return "Duros snipers";
        case 6: return "Aqualish thugs";
        case 7: return "Twi'lek assassins";
        case 8: return "Wookiee pit fighters";
        case 9: return "rakghouls";
        case 10: return "rakghoul fiends";
        case 11: return "kath hounds";
        case 12: return "kinraths";
        case 13: return "wraids";
        case 14: return "war droids";
    }
    return "";
}

// What one fighter of a kind is worth. Teego spends this on a wave, and he pays
// four credits for each point.
int KindCost(int nKind)
{
    switch (nKind)
    {
        case 1: return 8;
        case 2: return 8;
        case 3: return 12;
        case 4: return 12;
        case 5: return 9;
        case 6: return 9;
        case 7: return 10;
        case 8: return 17;
        case 9: return 7;
        case 10: return 13;
        case 11: return 9;
        case 12: return 9;
        case 13: return 17;
        case 14: return 12;
    }
    return 10;
}

string BossTemplate(int nBoss)
{
    switch (nBoss)
    {
        case 1: return "tn_b_ranc";
        case 2: return "tn_b_wook";
        case 3: return "tn_b_mand";
        case 4: return "tn_b_tran";
        case 5: return "tn_b_wraid";
        case 6: return "tn_b_droid";
    }
    return "";
}

string BossName(int nBoss)
{
    switch (nBoss)
    {
        case 1: return "a young rancor";
        case 2: return "Grarrk, the Wookiee champion";
        case 3: return "Dral, the exiled Mandalorian";
        case 4: return "Sskath, who collects hands";
        case 5: return "the Landlord, a very old wraid";
        case 6: return "Unit Nine, a droid that would not retire";
    }
    return "";
}

string CountName(int nCount)
{
    switch (nCount)
    {
        case 1: return "one";
        case 2: return "two";
        case 3: return "three";
        case 4: return "four";
        case 5: return "five";
    }
    return "six";
}

string GroupName(int nGroup)
{
    int nCount = nGroup % 8;
    return CountName(nCount) + " " + KindName(nGroup / 8, nCount);
}

string WaveName(int nWave)
{
    string sWave = GroupName(Wheel(TW_FIRST + nWave - 1));
    int nSecond = Wheel(TW_SECOND + nWave - 1);
    int nBoss = 0;
    if (nWave == Wheel(TW_WAVES)) nBoss = Wheel(TW_BOSS);
    if (nSecond > 0 && nBoss > 0) return sWave + ", " + GroupName(nSecond) + ", and " + BossName(nBoss);
    if (nSecond > 0) return sWave + " and " + GroupName(nSecond);
    if (nBoss > 0) return sWave + ", and " + BossName(nBoss);
    return sWave;
}

// As many fighters of a kind as nPoints can buy, from one to nMost.
int MakeGroup(int nKind, int nPoints, int nMost)
{
    int nCount = (nPoints + KindCost(nKind) / 2) / KindCost(nKind);
    if (nCount < 1) nCount = 1;
    if (nCount > nMost) nCount = nMost;
    return nKind * 8 + nCount;
}

int Worth(int nGroup)
{
    if (nGroup == 0) return 0;
    return KindCost(nGroup / 8) * (nGroup % 8);
}

// The bonus for wins in a row, in percent.
int StreakBonus()
{
    int nBonus = Wheel(TW_STREAK) * 10;
    if (nBonus > 50) nBonus = 50;
    return nBonus;
}

// Makes up a new fight. nTier is 1 to 3. A surprise pays a quarter more.
void SpinWheel(int nTier, int bSurprise)
{
    int nWaves = nTier + Random(2);
    int nPoints = 16 + nTier * 6;
    int nBoss = 0;
    if (nTier == 3 || (nTier == 2 && Random(3) == 0)) nBoss = Random(TW_BOSSES) + 1;
    int nWorth = 0;
    int i;
    for (i = 0; i < 4; i++)
    {
        int nFirst = 0;
        int nSecond = 0;
        if (i < nWaves)
        {
            int nHere = nPoints + Random(9);
            int nMost = 5;
            if (nBoss > 0 && i == nWaves - 1)
            {
                nHere = nHere / 2;
                nMost = 2;
            }
            int nKind = Random(TW_KINDS) + 1;
            if (Random(2) == 0)
            {
                nFirst = MakeGroup(nKind, nHere, nMost);
            }
            else
            {
                // The second kind is never the same as the first.
                int nOther = (nKind + Random(TW_KINDS - 1)) % TW_KINDS + 1;
                nFirst = MakeGroup(nKind, nHere / 2, 3);
                nSecond = MakeGroup(nOther, nHere / 2, 3);
            }
        }
        SetWheel(TW_FIRST + i, nFirst);
        SetWheel(TW_SECOND + i, nSecond);
        nWorth += Worth(nFirst) + Worth(nSecond);
    }
    if (nBoss > 0) nWorth += 40;
    int nPay = nWorth * 4;
    if (bSurprise) nPay = nPay * 5 / 4;
    nPay = nPay * (100 + StreakBonus()) / 100;
    if (nPay > 1200) nPay = 1200;
    SetWheel(TW_WAVES, nWaves);
    SetWheel(TW_BOSS, nBoss);
    SetWheel(TW_TIER, nTier);
    SetWheel(TW_PAY, (nPay + 5) / 10);

    // What Teego reads out.
    string sCard = "First, " + WaveName(1) + ".";
    if (nWaves == 1) sCard = "Only " + WaveName(1) + ".";
    for (i = 2; i <= nWaves; i++)
    {
        if (i == nWaves) sCard += " And last, " + WaveName(i) + ".";
        else sCard += " Then " + WaveName(i) + ".";
    }
    SetCustomToken(1501, sCard);
    SetCustomToken(1502, IntToString(Wheel(TW_PAY) * 10));
}

// Pays for a new spin, and makes the same kind of fight again.
void SpinAgain()
{
    TakeGoldFromCreature(20, GetPCSpeaker(), TRUE);
    SpinWheel(Wheel(TW_TIER), FALSE);
}

// The templates have 55 percent of the health that a fighter has against two
// people of level 3. Scripts only ever add health. Taking some away would count
// as damage, and Classic combat would pause while the screen is dark.
void Toughen(object oFoe, int nPercent)
{
    if (nPercent < 55) nPercent = 55;
    int nHealth = GetMaxHitPoints(oFoe) * nPercent / 55;
    SetMaxHitPoints(oFoe, nHealth);
    ApplyEffectToObject(DURATION_TYPE_INSTANT, EffectHeal(nHealth), oFoe);
}

// Makes a fighter fit the party. More people and higher levels make a fighter
// tougher, and one person alone or a lower level makes him weaker.
void Fit(object oFoe)
{
    int nOver = GetHitDice(GetFirstPC()) - 3;
    Toughen(oFoe, 60 + 20 * GetPartyMemberCount() + 14 * nOver);
    int nBonus = nOver / 2;
    if (nBonus > 5) nBonus = 5;
    if (nBonus > 0)
    {
        // DAMAGE_BONUS_1 to DAMAGE_BONUS_5 are the numbers 1 to 5.
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, EffectAttackIncrease(nBonus), oFoe);
        ApplyEffectToObject(DURATION_TYPE_PERMANENT, EffectDamageIncrease(nBonus), oFoe);
    }
}

void PutFoe(string sTemplate, location lPlace)
{
    object oFoe = CreateObject(OBJECT_TYPE_CREATURE, sTemplate, lPlace);
    DelayCommand(0.2, Fit(oFoe));
}

location Spot(int nSpot)
{
    switch (nSpot)
    {
        case 0: return Location(Vector(199.70, 88.60, 0.00), 90.0);
        case 1: return Location(Vector(194.50, 90.30, 0.00), 90.0);
        case 2: return Location(Vector(204.90, 90.30, 0.00), 90.0);
        case 3: return Location(Vector(190.60, 94.20, 0.00), 90.0);
        case 4: return Location(Vector(208.80, 94.20, 0.00), 90.0);
        case 5: return Location(Vector(197.10, 93.00, 0.00), 90.0);
        case 6: return Location(Vector(202.30, 93.00, 0.00), 90.0);
    }
    return Location(Vector(199.70, 88.60, 0.00), 90.0);
}

int PutGroup(int nGroup, int nSpot)
{
    int i;
    for (i = 0; i < nGroup % 8; i++)
    {
        PutFoe(KindTemplate(nGroup / 8), Spot(nSpot));
        nSpot++;
    }
    return nSpot;
}

void SendWheelWave(int nWave)
{
    int nSpot = 0;
    if (nWave == Wheel(TW_WAVES) && Wheel(TW_BOSS) > 0)
    {
        PutFoe(BossTemplate(Wheel(TW_BOSS)), Spot(0));
        nSpot = 1;
    }
    nSpot = PutGroup(Wheel(TW_FIRST + nWave - 1), nSpot);
    PutGroup(Wheel(TW_SECOND + nWave - 1), nSpot);
}

void WinWheel()
{
    int nPay = Wheel(TW_PAY) * 10;
    GiveGoldToCreature(GetFirstPC(), nPay);
    GiveXPToCreature(GetFirstPC(), nPay / 3);
    if (Wheel(TW_STREAK) < 100) SetWheel(TW_STREAK, Wheel(TW_STREAK) + 1);
    SetWheel(TW_LAST, 1);
}
