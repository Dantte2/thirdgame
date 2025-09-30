extends CharacterBody2D

@onready var anim_player = $AnimationPlayer
@onready var sprite = $Sprite2D  # Adjust path if your sprite node name/path differs

const GRAVITY = 900
const JUMP_SPEED = -400
const SPEED = 200
const DASH_SPEED = 600
const DASH_TIME = 0.2
const DASH_COOLDOWN = 1.5
const JUMP_QUEUE_TIME = 0.15
const COYOTE_TIME = 0.15

var dash_timer = 0.0
var dash_cooldown_timer = 0.0
var jump_queue_timer = 0.0
var coyote_timer = 0.0

enum PlayerState { IDLE, WALK, JUMP, DASH }

var state = PlayerState.IDLE

func _ready():
    change_state(PlayerState.IDLE)

func _physics_process(delta):
    # Update timers
    if dash_timer > 0:
        dash_timer -= delta
    if dash_cooldown_timer > 0:
        dash_cooldown_timer -= delta
    if jump_queue_timer > 0:
        jump_queue_timer -= delta
    if coyote_timer > 0:
        coyote_timer -= delta

    # Update coyote timer when on floor
    if is_on_floor():
        coyote_timer = COYOTE_TIME

    # Handle jump input queue
    if Input.is_action_just_pressed("jump"):
        jump_queue_timer = JUMP_QUEUE_TIME

    # Dash logic
    if dash_timer > 0:
        velocity.x = -DASH_SPEED if sprite.flip_h else DASH_SPEED
        velocity.y = 0
        move_and_slide()
        
        if dash_timer <= 0:
            update_state(0)  # Reset state when dash ends
        return  # Skip other movement while dashing

    # Normal movement & gravity
    if not is_on_floor():
        velocity.y += GRAVITY * delta
    else:
        velocity.y = 0

    var direction = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
    velocity.x = direction * SPEED

    # Flip sprite based on direction
    if direction > 0:
        sprite.flip_h = false
    elif direction < 0:
        sprite.flip_h = true

    # Jump if on floor or within coyote time AND jump queued
    if (is_on_floor() or coyote_timer > 0) and jump_queue_timer > 0:
        velocity.y = JUMP_SPEED
        jump_queue_timer = 0
        coyote_timer = 0

    # Dash input and cooldown check
    if Input.is_action_just_pressed("dash") and dash_timer <= 0 and dash_cooldown_timer <= 0:
        start_dash()
        return

    move_and_slide()
    update_state(direction)

func start_dash():
    dash_timer = DASH_TIME
    dash_cooldown_timer = DASH_COOLDOWN
    change_state(PlayerState.DASH)

func update_state(direction):
    if dash_timer > 0:
        change_state(PlayerState.DASH)
    elif not is_on_floor():
        change_state(PlayerState.JUMP)
    elif direction != 0:
        change_state(PlayerState.WALK)
    else:
        change_state(PlayerState.IDLE)

func change_state(new_state):
    if state == new_state:
        return
    
    state = new_state
    match state:
        PlayerState.IDLE:
            anim_player.play("idle")
        PlayerState.WALK:
            anim_player.play("walk")
        PlayerState.JUMP:
            anim_player.play("jump")
        PlayerState.DASH:
            anim_player.play("dash")
