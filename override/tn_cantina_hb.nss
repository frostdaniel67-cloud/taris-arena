// Runs every six seconds in the cantina of the Lower City. It brings Dunn in, also in
// a saved game that has been here before.

void main()
{
    if (!GetIsObjectValid(GetObjectByTag("tn_dunn")))
    {
        CreateObject(OBJECT_TYPE_CREATURE, "tn_dunn", Location(Vector(128.00, 106.00, 0.00), 75.0));
    }
}
