using UnityEngine;

public class CameraFightFollow : MonoBehaviour
{
    public Transform panda, farabe;
    public Vector3 offset = new Vector3(0, 4.2f, -7.5f);
    public float followSpeed = 5f;
    public float minDistance = 5f, maxDistance = 9f;

    void LateUpdate()
    {
        if (!panda || !farabe) return;
        Vector3 center = (panda.position + farabe.position) * .5f;
        float distance = Vector3.Distance(panda.position, farabe.position);
        Vector3 desired = center + offset * Mathf.Clamp(distance / 4f, minDistance / 7f, maxDistance / 7f);
        transform.position = Vector3.Lerp(transform.position, desired, followSpeed * Time.deltaTime);
        transform.LookAt(center + Vector3.up * 1.2f);
    }
}
