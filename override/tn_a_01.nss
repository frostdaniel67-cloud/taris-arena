// What happens when somebody says a line.
#include "tn_inc_watch"

void main()
{
    AssignCommand(GetFirstPC(), DelayCommand(0.6, StartNewModule("tn_ring", "tn_wp_in")));
}
