local log_path = os.getenv("OK_PLAYER_LOG_PATH")
local last_path = os.getenv("OK_PLAYER_LAST_PATH")

if not log_path or log_path == "" then
    local home = os.getenv("HOME") or "/tmp"
    log_path = home .. "/mpv_logs/playback.tsv"
end

local function new_state()
    return {
        path = "",
        idx = -1, -- 0-based
        pos = -1,
        dur = -1,
        title = "",
    }
end

local curr = new_state()
local prev = new_state()
local active_path = ""
local active_idx = -1
local wrote_end_for_current = false
local wrote_shutdown = false

local function ensure_parent_dir(file_path)
    local dir = file_path:match("^(.*)/[^/]+$")
    if dir and dir ~= "" then
        os.execute(string.format("mkdir -p %q", dir))
    end
end

local function sanitize(s)
    return (s or ""):gsub("[\r\n\t]", " ")
end

local function sync_from_mpv(target)
    local path = mp.get_property("path")
    if path and path ~= "" then
        target.path = path
    end

    local pl_pos = mp.get_property_number("playlist-pos")
    if pl_pos and pl_pos >= 0 then
        target.idx = math.floor(pl_pos)
    end

    local pos = mp.get_property_number("time-pos")
    if pos and pos >= 0 then
        target.pos = pos
    end

    local dur = mp.get_property_number("duration")
    if dur and dur >= 0 then
        target.dur = dur
    end

    local title = mp.get_property("media-title")
    if title and title ~= "" then
        target.title = title
    end
end

local function copy_state(src)
    return {
        path = src.path,
        idx = src.idx,
        pos = src.pos,
        dur = src.dur,
        title = src.title,
    }
end

local function fmt_idx(idx)
    if idx and idx >= 0 then
        return tostring(idx), tostring(idx + 1) -- 0始まり, 1始まり
    end
    return "", ""
end

local function append_tsv(event_name, reason, cur_s, prev_s)
    ensure_parent_dir(log_path)

    local f, err = io.open(log_path, "a")
    if not f then
        mp.msg.error("playback_log: failed to open " .. tostring(log_path) .. " (" .. tostring(err) .. ")")
        return
    end

    local ts = os.date("%Y-%m-%dT%H:%M:%S%z")
    local c_idx0, c_idx1 = fmt_idx(cur_s.idx)
    local p_idx0, p_idx1 = fmt_idx(prev_s.idx)

    f:write(string.format(
        "%s\tevent=%s\treason=%s\tidx=%s\tno=%s\tpos=%.3f\tdur=%.3f\tpath=%s\tprev_idx=%s\tprev_no=%s\tprev_path=%s\ttitle=%s\tprev_title=%s\n",
        ts,
        event_name,
        reason or "",
        c_idx0,
        c_idx1,
        cur_s.pos or -1,
        cur_s.dur or -1,
        sanitize(cur_s.path),
        p_idx0,
        p_idx1,
        sanitize(prev_s.path),
        sanitize(cur_s.title),
        sanitize(prev_s.title)
    ))
    f:flush()
    f:close()
end

local function write_last_env(s)
    if not last_path or last_path == "" or not s.path or s.path == "" then
        return
    end
    ensure_parent_dir(last_path)
    local lf, lerr = io.open(last_path, "w")
    if not lf then
        mp.msg.error("playback_log: failed to open " .. tostring(last_path) .. " (" .. tostring(lerr) .. ")")
        return
    end
    local idx_val = (s.idx and s.idx >= 0) and tostring(s.idx) or "0"
    local pos_val = (s.pos and s.pos >= 0) and s.pos or 0
    lf:write(string.format(
        "LAST_IDX=%s\nLAST_NO=%d\nLAST_POS=%.3f\nLAST_PATH=%q\n",
        idx_val,
        tonumber(idx_val) + 1,
        pos_val,
        s.path
    ))
    lf:flush()
    lf:close()
end

mp.observe_property("time-pos", "number", function(_, val)
    if val and val >= 0 then
        curr.pos = val
    end
end)

mp.register_event("start-file", function()
    local incoming = new_state()
    sync_from_mpv(incoming)

    -- 直前に再生していた曲（または直前まで対象だった曲）を prev として保持
    if active_path ~= "" and active_path ~= incoming.path then
        prev = copy_state(curr)
    elseif curr.path ~= "" and curr.path ~= incoming.path then
        prev = copy_state(curr)
    end

    curr = incoming
    active_path = curr.path
    active_idx = curr.idx
    wrote_end_for_current = false
    wrote_shutdown = false
end)

mp.register_event("file-loaded", function()
    sync_from_mpv(curr)
    active_path = curr.path
    active_idx = curr.idx

    append_tsv("start", "file-loaded", curr, prev)
    write_last_env(curr)
end)

mp.register_event("end-file", function(ev)
    local reason = ev.reason or ""
    -- end-file 時点では time-pos が落ちていることがあるため、キャッシュ値を優先して補完
    local snap = copy_state(curr)
    local cur_pos = mp.get_property_number("time-pos")
    if cur_pos and cur_pos >= 0 then
        snap.pos = cur_pos
    end
    if snap.path == "" then
        local p = mp.get_property("path")
        if p then snap.path = p end
    end
    if snap.idx < 0 and active_idx >= 0 then
        snap.idx = active_idx
    end

    local event_name = "end"
    if reason == "quit" then
        event_name = "quit"
    elseif reason == "error" then
        event_name = "error"
    elseif reason == "eof" then
        event_name = "eof"
    end

    append_tsv(event_name, reason, snap, prev)
    write_last_env(snap)

    prev = copy_state(snap)
    wrote_end_for_current = true
    if reason == "quit" then
        wrote_shutdown = true
    end
end)

mp.register_event("shutdown", function()
    if wrote_shutdown then
        return
    end
    local snap = copy_state(curr)
    if snap.path == "" then
        snap = copy_state(prev)
    end
    if snap.path ~= "" then
        append_tsv("quit", "shutdown", snap, prev)
        write_last_env(snap)
    end
    wrote_shutdown = true
end)