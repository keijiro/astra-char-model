using UnityEngine;

namespace Knight {

public sealed class KnightCamera : MonoBehaviour
{
    [field:SerializeField]
    public Transform Target { get; set; }

    [field:SerializeField, Min(0.01f)]
    public float FollowTime { get; set; } = 0.18f;

    Vector3 _velocity;

    void LateUpdate()
    {
        if (Target == null) return;
        transform.position = Vector3.SmoothDamp
            (transform.position, Target.position, ref _velocity, FollowTime);
    }
}

} // namespace Knight
