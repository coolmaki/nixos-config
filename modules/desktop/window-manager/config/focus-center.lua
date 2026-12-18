-- focus-center layout for Hyprland
-- Centered master window with slave columns on each side.
-- Grid: 4 columns x 2 rows. Master occupies center 2x2 (cols 2-3).
-- Windows alternate left/right after the master.
-- A single slave on a side spans the full column height.
-- Overflow windows (>2 per side) are hidden offscreen.
-- Cycle through pages with hl.dsp.layoutmsg("cycle").

local GRID_COLS   = 4
local GRID_ROWS   = 2
local MASTER_COLS = 2

-- Current page of side windows (0 = first pair, 1 = second pair, ...)
local cycle = 0

-- Calculate a grid cell as a box.
local function cell_box(area, col, row)
    local cw = area.w / GRID_COLS
    local rh = area.h / GRID_ROWS
    return {
        x = area.x + (col - 1) * cw,
        y = area.y + (row - 1) * rh,
        w = cw,
        h = rh,
    }
end

-- Place one side column (left or right).
-- windows: list of target indices for this column
-- start:    which pair to show (1-based, e.g. 1 = first pair)
-- col:      grid column number (1 = left, GRID_COLS = right)
local function place_side(targets, area, windows, start, col)
    local count = #windows
    local visible = {}
    for i = start, math.min(start + 1, count) do
        table.insert(visible, windows[i])
    end

    local hidden = { x = area.x + area.w + 100, y = area.y, w = 1, h = 1 }

    if #visible == 1 then
        -- Single window: full column height (vertically centered)
        targets[visible[1]]:place({
            x = area.x + (col - 1) * area.w / GRID_COLS,
            y = area.y,
            w = area.w / GRID_COLS,
            h = area.h,
        })
    elseif #visible == 2 then
        targets[visible[1]]:place(cell_box(area, col, 1))
        targets[visible[2]]:place(cell_box(area, col, 2))
    end

    -- Hide invisible windows offscreen
    for i, wi in ipairs(windows) do
        if i < start or i > start + 1 then
            targets[wi]:place(hidden)
        end
    end
end

hl.layout.register("focus-center", {
    recalculate = function(ctx)
        local n = #ctx.targets
        if n == 0 then return end

        -- Master: columns 2-3, full height
        ctx.targets[1]:place({
            x = ctx.area.x + ctx.area.w / GRID_COLS,
            y = ctx.area.y,
            w = ctx.area.w * MASTER_COLS / GRID_COLS,
            h = ctx.area.h,
        })

        -- Build left/right window lists (alternating, starting left)
        local left  = {}
        local right = {}
        local side  = "left"
        for i = 2, n do
            if side == "left" then
                table.insert(left, i)
                side = "right"
            else
                table.insert(right, i)
                side = "left"
            end
        end

        -- Clamp cycle offset to valid range
        local max_pages = math.max(
            math.max(0, math.ceil(#left  / 2) - 1),
            math.max(0, math.ceil(#right / 2) - 1)
        )
        cycle = math.min(cycle, max_pages)

        local start = cycle * 2 + 1

        -- Place side columns
        place_side(ctx.targets, ctx.area, left,  start, 1)
        place_side(ctx.targets, ctx.area, right, start, GRID_COLS)
    end,

    layout_msg = function(ctx, msg)
        if msg == "cycle" then
            local n = #ctx.targets
            local max_pages = math.floor((n - 1) / 4)
            cycle = (cycle + 1) % math.max(1, max_pages + 1)
        end
    end,
})