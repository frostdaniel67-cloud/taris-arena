// The door of the ring. Between fights it leads back to the back room. During a
// fight it asks first, because whoever leaves loses.
#include "tn_inc_ring"

void main()
{
    if (Num(TN_ROUND) == 0) GoHome();
    else AssignCommand(GetFirstPC(), ActionStartConversation(GetFirstPC(), "tn_door", FALSE, CONVERSATION_TYPE_CINEMATIC, TRUE));
}
