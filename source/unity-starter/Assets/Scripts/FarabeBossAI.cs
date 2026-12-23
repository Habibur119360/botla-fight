using UnityEngine;

public class FarabeBossAI : MonoBehaviour
{
    public Transform panda;
    public MobileFighterController movement;
    public FighterCombat combat;
    public FighterHealth health;
    public float attackRange = 1.75f, thinkEvery = .55f;
    float nextThink;
    bool defeated;

    void Start()
    {
        if (!movement) movement = GetComponent<MobileFighterController>();
        if (!combat) combat = GetComponent<FighterCombat>();
        if (!health) health = GetComponent<FighterHealth>();
        if (health) health.onDefeated.AddListener(Defeat);
    }

    void Update()
    {
        if (defeated || !panda || Time.time < nextThink) return;
        nextThink = Time.time + thinkEvery;
        float distance = Vector3.Distance(transform.position, panda.position);

        if (distance > attackRange)
        {
            movement.SetMove(Vector2.up);
            combat.SetBlock(false);
        }
        else
        {
            movement.StopMove();
            float hpRatio = health.currentHealth / health.maxHealth;
            if (hpRatio < .28f && Random.value < .4f) combat.SetBlock(true);
            else
            {
                combat.SetBlock(false);
                if (Random.value < .65f) combat.Punch();
                else combat.Kick();
                if (Random.value < .15f) combat.Special();
            }
        }
    }

    void Defeat()
    {
        defeated = true;
        movement.StopMove();
        combat.SetDefeated();
    }
}
