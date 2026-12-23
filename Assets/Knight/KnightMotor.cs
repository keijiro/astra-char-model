using UnityEngine;
using UnityEngine.InputSystem;

namespace Knight {

[RequireComponent(typeof(Animator))]
public sealed class KnightMotor : MonoBehaviour
{
    [field:SerializeField, Min(0)]
    public float Speed { get; set; } = ClipSpeed;

    [field:SerializeField, Min(0)]
    public float TurnSpeed { get; set; } = 720;

    // Distance travelled in one second at the Walk clip's original rate.
    const float ClipSpeed = 1.35f;
    static readonly int SpeedID = Animator.StringToHash("Speed");

    Animator _animator;
    Vector3 _motion;

    void Awake() => _animator = GetComponent<Animator>();

    static Vector2 ReadDirection()
    {
        var pad = Gamepad.current?.leftStick.ReadValue() ?? Vector2.zero;
        var keys = Keyboard.current;
        if (keys == null) return pad;

        var direction = Vector2.zero;
        if (keys.wKey.isPressed || keys.upArrowKey.isPressed) direction.y++;
        if (keys.sKey.isPressed || keys.downArrowKey.isPressed) direction.y--;
        if (keys.dKey.isPressed || keys.rightArrowKey.isPressed) direction.x++;
        if (keys.aKey.isPressed || keys.leftArrowKey.isPressed) direction.x--;
        return direction == Vector2.zero ? pad : direction.normalized;
    }

    void Update()
    {
        var input = ReadDirection();
        var direction = new Vector3(input.x, 0, input.y);
        if (direction.sqrMagnitude > 0)
        {
            var target = Quaternion.LookRotation(direction);
            transform.rotation = Quaternion.RotateTowards
                (transform.rotation, target, TurnSpeed * Time.deltaTime);
        }

        _motion = Vector3.MoveTowards(_motion, direction, 9 * Time.deltaTime);
        transform.position += _motion * (Speed * Time.deltaTime);

        var speed = _motion.magnitude * Speed;
        _animator.SetFloat(SpeedID, speed / ClipSpeed);
    }
}

} // namespace Knight
