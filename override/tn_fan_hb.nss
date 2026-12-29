// OnHeartbeat of everybody who watches. They cheer while somebody fights.
#include "tn_inc_ring"

void main()
{
    if (GetIsInConversation(OBJECT_SELF)) return;
    if (Num(TN_ROUND) > 0 || Num(TN_CHEER) > 0)
    {
        switch (Random(5))
        {
            case 0: ActionPlayAnimation(ANIMATION_FIREFORGET_VICTORY1); break;
            case 1: ActionPlayAnimation(ANIMATION_FIREFORGET_VICTORY2); break;
            case 2: ActionPlayAnimation(ANIMATION_FIREFORGET_VICTORY3); break;
            case 3: ActionPlayAnimation(ANIMATION_FIREFORGET_TAUNT); break;
        }
        return;
    }
    switch (Random(12))
    {
        case 0: ActionPlayAnimation(ANIMATION_LOOPING_TALK_LAUGHING, 1.0, 3.0); break;
        case 1: ActionPlayAnimation(ANIMATION_LOOPING_TALK_NORMAL, 1.0, 4.0); break;
        case 2: ActionPlayAnimation(ANIMATION_FIREFORGET_PAUSE_SCRATCH_HEAD); break;
        case 3: ActionPlayAnimation(ANIMATION_FIREFORGET_PAUSE_BORED); break;
    }
}
