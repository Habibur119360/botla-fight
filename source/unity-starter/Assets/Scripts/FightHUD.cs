using UnityEngine;
using UnityEngine.UI;
using TMPro;
using UnityEngine.SceneManagement;

public class FightHUD : MonoBehaviour
{
    public FighterHealth panda, farabe;
    public Slider pandaBar, farabeBar;
    public TMP_Text roundText;
    bool ended;

    void Start()
    {
        if (roundText) roundText.text = "PANDA  VS  FARABE";
        if (panda) panda.onDefeated.AddListener(() => EndFight("FARABE WINS"));
        if (farabe) farabe.onDefeated.AddListener(() => EndFight("PANDA WINS"));
    }

    void Update()
    {
        if (pandaBar && panda) pandaBar.value = panda.currentHealth / panda.maxHealth;
        if (farabeBar && farabe) farabeBar.value = farabe.currentHealth / farabe.maxHealth;
    }

    void EndFight(string result)
    {
        if (ended) return;
        ended = true;
        if (roundText) roundText.text = result;
    }

    public void RestartRound()
    {
        Time.timeScale = 1;
        SceneManager.LoadScene(SceneManager.GetActiveScene().buildIndex);
    }
}
