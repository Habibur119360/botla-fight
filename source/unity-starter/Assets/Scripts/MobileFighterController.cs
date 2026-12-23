using UnityEngine;

[RequireComponent(typeof(CharacterController))]
public class MobileFighterController : MonoBehaviour
{
    public float moveSpeed = 3.8f, turnSpeed = 10f;
    public Transform opponent;
    public Animator animator;
    CharacterController cc;
    Vector2 input;
    bool blocking;

    void Awake() { cc = GetComponent<CharacterController>(); }
    public void SetMove(Vector2 value) { input = Vector2.ClampMagnitude(value, 1f); }
    public void StopMove() { input = Vector2.zero; }
    public void SetBlock(bool value)
    {
        blocking = value;
        FighterCombat combat = GetComponent<FighterCombat>();
        if (combat) combat.SetBlock(value);
    }

    void Update()
    {
        Vector3 move = new Vector3(input.x, 0, input.y);
        cc.SimpleMove(move * moveSpeed);
        if (opponent)
        {
            Vector3 look = opponent.position - transform.position;
            look.y = 0;
            if (look.sqrMagnitude > .01f)
                transform.rotation = Quaternion.Slerp(transform.rotation, Quaternion.LookRotation(look), turnSpeed * Time.deltaTime);
        }
        if (animator)
        {
            animator.SetFloat("Move", input.magnitude);
            animator.SetBool("Block", blocking);
        }
    }
}
