' Hopping Bunnies — scene logic
'
' How it works:
'   - 4 bunnies share one greyscale 4-frame hop cycle
'     (pkg:/images/bunny_hop_0..3.png). Each bunny Poster gets a
'     blendColor tint, so one sprite set becomes 4 colored bunnies.
'   - Bunnies roam the whole meadow on BOTH axes: each bunny has a
'     ground position (x, y) anywhere in the field, and every hop is a
'     parabolic arc from its current ground spot to a new one. The
'     sprite frame follows the hop phase (crouch -> launch -> air ->
'     land). Between hops a bunny pauses, then picks a new target.
'   - Depth cue: a bunny higher on the screen (farther back in the
'     meadow) is drawn a little smaller; nearer the bottom it is a
'     little bigger. Scaling anchors at the feet (scaleRotateCenter),
'     so bunnies stay planted on their ground spot.
'   - Random event: every ~15-35 s a carrot drops from the top of the
'     screen onto a random spot in the field. While it falls, every
'     bunny retargets to the carrot's landing spot. When a bunny
'     arrives, the carrot is "eaten" and wandering resumes.
'
' The field: x is the sprite's left edge (20..1650). y is the
' sprite's top edge while standing (380..740), so a bunny's feet
' (y + 288) stay on the meadow between ~668 and ~1028 of 1080.
'
' TODOs for whoever polishes this:
'   - Flip sprites when a bunny hops left (scaleRotateCenter /
'     rotation trick, or pre-flipped copies of the frames).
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
        node.scaleRotateCenter = [123.0, 288.0]   ' anchor scaling at the feet
        b = {
            node: node,
            x: 150.0 + i * 420.0,
            y: 430.0 + i * 80.0,
            fromX: 0.0, toX: 0.0,
            fromY: 0.0, toY: 0.0,
            phase: rnd(0),        ' 0..1 across one hop
            hopping: false,
            pauseTicks: i * 5
        }
        b.fromX = b.x
        b.toX = b.x
        b.fromY = b.y
        b.toY = b.y
        renderBunny(b, 0.0)
        m.bunnies.push(b)
    end for

    ' landY = the standing-y a bunny would have at the carrot's spot;
    ' the carrot sprite is shorter, so its own landing translation is
    ' landY + 115 (its bottom lands at the same ground line).
    m.carrot = { active: false, falling: false, x: 0.0, y: 0.0, landY: 560.0, ticksUntil: 150 }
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
            b.fromY = b.y
            if m.carrot.active then
                ' Head for the carrot's ground spot, but cap the step
                ' so the hop pace stays natural; the next hop closes
                ' the rest of the distance.
                tx = m.carrot.x - 60 + rnd(0) * 120
                ty = m.carrot.landY + (rnd(0) - 0.5) * 40
                b.toX = b.x + clamp(tx - b.x, -300.0, 300.0)
                b.toY = b.y + clamp(ty - b.y, -150.0, 150.0)
            else
                b.toX = clamp(b.x + (rnd(0) - 0.5) * 600, 20, 1650)
                b.toY = clamp(b.y + (rnd(0) - 0.5) * 280, 380, 740)
            end if
        end if
        renderBunny(b, 0.0)
        return
    end if

    b.phase = b.phase + 0.2
    if b.phase >= 1.0 then
        b.phase = 0.0
        b.x = b.toX
        b.y = b.toY
        b.hopping = false
        b.pauseTicks = 3 + int(rnd(0) * 10)
        renderBunny(b, 0.0)
        if m.carrot.active and not m.carrot.falling and abs(b.x - m.carrot.x) < 120 and abs(b.y - m.carrot.landY) < 95 then
            eatCarrot()
        end if
        return
    end if

    b.x = b.fromX + (b.toX - b.fromX) * b.phase
    b.y = b.fromY + (b.toY - b.fromY) * b.phase
    hopHeight = 110.0 * 4.0 * b.phase * (1.0 - b.phase)   ' parabola, peak mid-hop
    frameIdx = int(b.phase * 3.99)
    b.node.uri = m.frames[frameIdx]
    renderBunny(b, hopHeight)
end sub

sub renderBunny(b as Object, hopHeight as Float)
    ' Depth scale from the feet position: ~0.80 at the back of the
    ' meadow (feet at 668) up to ~1.08 at the front (feet at 1028).
    feetY = b.y + 288.0
    s = 0.80 + (feetY - 668.0) / 360.0 * 0.28
    s = clamp(s, 0.78, 1.10)
    b.node.scale = [s, s]
    b.node.translation = [b.x, b.y - hopHeight]
end sub

sub stepCarrot()
    c = m.carrot
    if not c.active then
        c.ticksUntil = c.ticksUntil - 1
        if c.ticksUntil <= 0 then
            c.active = true
            c.falling = true
            c.x = 120 + rnd(0) * 1550
            c.landY = 400.0 + rnd(0) * 320.0
            c.y = -200.0
            m.carrotNode.visible = true
        end if
        return
    end if
    if c.falling then
        c.y = c.y + 45.0
        landTransY = c.landY + 115.0
        if c.y >= landTransY then
            c.y = landTransY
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
