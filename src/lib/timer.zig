pub const Timer = struct {
    end_time_sec: f32,
    start_time_sec: f32 = 0.0,
    elapsed_time_sec: f32 = 0.0,
    state: enum { Stopped, Running, Paused, Finished } = .Stopped,

    pub fn init(end_time_sec: f32) Timer {
        return Timer{ .end_time_sec = end_time_sec };
    }

    pub fn togglePause(self: *Timer) void {
        if (self.state == .Running) {
            self.state = .Paused;
        } else if (self.state == .Paused) self.state = .Running;
    }

    pub fn reset(self: *Timer) void {
        self.state = .Stopped;
        self.elapsed_time_sec = 0.0;
    }

    pub fn restart(self: *Timer) void {
        self.reset();
        self.start();
    }

    pub fn start(self: *Timer) void {
        if (self.state != .Paused) self.elapsed_time_sec = 0.0;
        self.state = .Running;
    }

    pub fn stop(self: *Timer) void {
        self.state = .Stopped;
    }

    pub fn update(self: *Timer, delta_time: f32) void {
        if (self.state != .Running) return;
        if (self.elapsed_time_sec > self.end_time_sec) {
            self.state = .Finished;
        } else self.elapsed_time_sec += delta_time;
    }
};
