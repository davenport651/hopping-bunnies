' Hopping Bunnies — scene logic (STARTER SCAFFOLD, untested on hardware)
'
' How it works:
'   - 4 bunnies share one greyscale 4-frame hop cycle
'     (pkg:/images/bunny_hop_0..3.png). Each bunny Poster gets a
'     blendColor tint, so one sprite set becomes 4 colored bunnies.
'   - Every timer tick, each bunny advances one step of a parabolic hop
'     toward its target; the sprite frame follows the hop phase
'     (crouch -> launch -> air -> land). Between hops it pauses, then
'     picks a new random nearby target.
'   - Random event: every ~15-35 s a carrot drops from the top of the
'     screen at a random x. While it falls, every bunny retargets to
'     the carrot's landing spot. When a bunny arrives, the carrot is
'     "eaten" and wandering resumes.
'
' TODOs for whoever polishes this:
'   - Flip sprites when a bunny hops left (scaleRotateCenter / rotation
'     trick, or pre-flipped copies of the frames).
'   - The frame sequence order may need tuning once seen on a real TV.
'   - Timer-driven motion is simple; SceneGraph Animation nodes with
'     Vector2DFieldInterpolator are the fancier documented route.

sub init()
    m.tick = m.top.findNode("tickTimer")
    m.carrotNode = m.top.findNode("carrot")
    m.tick.observeField("fire", "onTick")

    m.frames = [
        "pkg:/images/bunny_hop_0.png",
        "pkg:/images/bunny_hop_1.png",
        "pkg:/images/bunny_hop_2.png",
        "pkg:/images/bunny_hop_3.png"
    ]
    ' Pink, yellow, blue, brown-ish — matches the concept art.
    tints = ["0xF49AC1FF", "0xF9E076FF", "0x6FA8DCFF", "0xB07D4FFF"]

    m.bunnies = []
    for i = 0 to 3
        node = m.top.findNode("bunny" + i.toStr())
        node.uri = m.frames[0]
        node.blendColor = tints[i]
        b = {
            node: node,
            x: 150.0 + i * 420.0,
            groundY: 700.0,
            fromX: 0.0, toX: 0.0,
            phase: rnd(0),        ' 0..1 across one hop
            hopping: false,
            pauseTicks: i * 5
        }
        b.fromX = b.x
        b.toX = b.x
        m.bunnies.push(b)
    end for

    m.carrot = { active: false, falling: false, x: 0.0, y: 0.0, groundY: 880.0, ticksUntil: 150 }
    m.tick.control = "start"
end sub

sub onTick()
    stepCarrot()
    for each b in m.bunnies
        stepBunny(b)
    end for
end sub

sub stepBunny(b as Object)
    if not b.hopping then
        b.pauseTicks = b.pauseTicks - 1
        b.node.uri = m.frames[0]
        if b.pauseTicks <= 0 then
            b.hopping = true
            b.phase = 0.0
            b.fromX = b.x
            if m.carrot.active then
                b.toX = m.carrot.x - 60 + rnd(0) * 120
            else
                b.toX = clamp(b.x + (rnd(0) - 0.5) * 500, 20, 1650)
            end if
        end if
        renderBunny(b, 0.0)
        return
    end if

    b.phase = b.phase + 0.2
    if b.phase >= 1.0 then
        b.phase = 0.0
        b.x = b.toX
        b.hopping = false
        b.pauseTicks = 3 + int(rnd(0) * 10)
        renderBunny(b, 0.0)
        if m.carrot.active and not m.carrot.falling and abs(b.x - m.carrot.x) < 110 then
            eatCarrot()
        end if
        return
    end if

    b.x = b.fromX + (b.toX - b.fromX) * b.phase
    hopHeight = 110.0 * 4.0 * b.phase * (1.0 - b.phase)   ' parabola, peak mid-hop
    frameIdx = int(b.phase * 3.99)
    b.node.uri = m.frames[frameIdx]
    renderBunny(b, hopHeight)
end sub

sub renderBunny(b as Object, hopHeight as Float)
    b.node.translation = [b.x, b.groundY - hopHeight]
end sub

sub stepCarrot()
    c = m.carrot
    if not c.active then
        c.ticksUntil = c.ticksUntil - 1
        if c.ticksUntil <= 0 then
            c.active = true
            c.falling = true
            c.x = 120 + rnd(0) * 1650
            c.y = -200.0
            m.carrotNode.visible = true
        end if
        return
    end if
    if c.falling then
        c.y = c.y + 45.0
        if c.y >= c.groundY then
            c.y = c.groundY
            c.falling = false
        end if
        m.carrotNode.translation = [c.x, c.y]
    end if
end sub

sub eatCarrot()
    m.carrot.active = false
    m.carrot.falling = false
    m.carrot.ticksUntil = 125 + int(rnd(0) * 170)   ' ~15-35 s at 0.12 s/tick
    m.carrotNode.visible = false
end sub

function clamp(v as Float, lo as Float, hi as Float) as Float
    if v < lo then return lo
    if v > hi then return hi
    return v
end function
