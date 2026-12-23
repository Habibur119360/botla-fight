using UnityEngine;

public class FighterCombat : MonoBehaviour
{
    public FighterHealth opponentHealth;
    public Animator animator;
    public Transform hitPoint;
    public float punchDamage = 8f, kickDamage = 12f, specialDamage = 22f;
    public float hitDistance = 1.8f;
    public float cooldown = 0.45f;
    public AudioSource audioSource;
    public AudioClip punchClip, kickClip, hitClip, specialClip, pandaVoiceClip;
    float nextAttack;
    bool defeated;

    public void Punch() => DoAttack(punchDamage, "Punch", punchClip);
    public void Kick() => DoAttack(kickDamage, "Kick", kickClip);
    public void Special() => DoAttack(specialDamage, "Special", specialClip);

    void DoAttack(float damage, string trigger, AudioClip clip)
    {
        if (defeated || Time.time < nextAttack) return;
        nextAttack = Time.time + cooldown;
        if (animator) animator.SetTrigger(trigger);
        Play(clip);
        if (opponentHealth && Vector3.Distance(transform.position, opponentHealth.transform.position) <= hitDistance)
        {
            opponentHealth.TakeDamage(damage);
            Play(hitClip);
        }
    }

    public void SetBlock(bool value)
    {
        FighterHealth own = GetComponent<FighterHealth>();
        if (own) own.isBlocking = value;
        if (animator) animator.SetBool("Block", value);
    }

    public void OnHitVoice()
    {
        // Add this method to an animation event on Panda's hit/reaction clip.
        Play(pandaVoiceClip);
    }

    public void SetDefeated()
    {
        defeated = true;
        if (animator) animator.SetTrigger("Defeat");
    }

    void Play(AudioClip clip)
    {
        if (audioSource && clip) audioSource.PlayOneShot(clip);
    }
}
