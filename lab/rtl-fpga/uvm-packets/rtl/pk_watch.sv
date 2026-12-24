// Traffic windows of one agent, same rule as bench_monitor in uvm-reference-bench/uvm/slave_agent.svh (saw_request and traffic_check).
// Order inside a cycle, as today: the agent may be told to stop watching, then the request is counted, then the window is checked.
module pk_watch (
  input  logic        clock, reset, on,     // on = this agent is in use
  input  logic [31:0] cycle, window,
  input  logic        finished,             // from this cycle on the agent may be quiet
  input  logic        saw,                  // first beat of a request
  input  logic        skip,                 // no window check in this cycle
  output logic        silent                // combinational: a window closes now without a request
);
  logic        watching, started, any;
  logic [31:0] last_req, win_start, longest, requests, from;
  logic [15:0] windows;
  wire         w     = watching & ~finished;
  wire  [31:0] start = saw & ~started ? cycle : win_start;
  wire         close = on & ~reset & w & ~skip & (cycle - start >= window);
  wire  [31:0] quiet = cycle - last_req;
  assign silent = close & ~(any | saw);
  always_ff @(posedge clock)
    if (reset) begin
      watching <= 1'b1; started <= 1'b0; any <= 1'b0; last_req <= 32'd0; win_start <= 32'd0; longest <= 32'd0;
      requests <= 32'd0; windows <= 16'd0; from <= 32'd0;
    end else if (on) begin
      watching <= w & ~silent;
      if (saw) begin started <= 1'b1; last_req <= cycle; requests <= requests + 32'd1; end
      if (((saw & started & w) | silent) & (quiet > longest)) longest <= quiet;
      if (close) begin windows <= windows + 16'd1; win_start <= cycle; from <= start; any <= 1'b0; end
      else begin win_start <= start; any <= any | saw; end
    end
endmodule
