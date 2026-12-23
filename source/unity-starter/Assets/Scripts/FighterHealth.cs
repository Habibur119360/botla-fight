using UnityEngine;
using UnityEngine.Events;

public class FighterHealth : MonoBehaviour
{
    public float maxHealth = 100f;
    public float currentHealth;
    public bool isBlocking;
    public UnityEvent onDefeated;

    void Awake() { currentHealth = maxHealth; }

    public void TakeDamage(float damage)
    {
        if (currentHealth <= 0) return;
        currentHealth = Mathf.Max(0, currentHealth - (isBlocking ? damage * 0.25f : damage));
        if (currentHealth <= 0) onDefeated?.Invoke();
    }

    public void ResetHealth()
    {
        currentHealth = maxHealth;
        isBlocking = false;
    }
}
