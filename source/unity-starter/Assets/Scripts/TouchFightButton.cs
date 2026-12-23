using UnityEngine;
using UnityEngine.EventSystems;

public class TouchFightButton : MonoBehaviour, IPointerDownHandler, IPointerUpHandler
{
    public FighterCombat combat;
    public MobileFighterController controller;
    public ButtonAction action;
    public enum ButtonAction { Punch, Kick, Special, Block, Forward, Back, Left, Right }

    public void OnPointerDown(PointerEventData eventData)
    {
        if (combat)
        {
            if (action == ButtonAction.Punch) combat.Punch();
            if (action == ButtonAction.Kick) combat.Kick();
            if (action == ButtonAction.Special) combat.Special();
        }
        if (controller)
        {
            if (action == ButtonAction.Block) controller.SetBlock(true);
            if (action == ButtonAction.Forward) controller.SetMove(Vector2.up);
            if (action == ButtonAction.Back) controller.SetMove(Vector2.down);
            if (action == ButtonAction.Left) controller.SetMove(Vector2.left);
            if (action == ButtonAction.Right) controller.SetMove(Vector2.right);
        }
    }

    public void OnPointerUp(PointerEventData eventData)
    {
        if (controller) { controller.StopMove(); controller.SetBlock(false); }
    }
}
