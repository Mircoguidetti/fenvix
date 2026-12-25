// saturating mac, round, leading zeros, fixed point, 65..128 bit arithmetic with carry pieces
module f01(input clk, input signed [35:0] a, input signed [35:0] b, input en, input [6:0] sh, output reg signed [71:0] acc, output [72:0] s, output ov, output [6:0] lz, output signed [71:0] rs, output lt, output reg [71:0] sat);
  wire signed [71:0] p = a * b; assign s = {acc[71], acc} + {p[71], p}; assign ov = s[72] ^ s[71];
  always @(posedge clk) if (en) acc <= ov ? {s[72], {71{~s[72]}}} : s[71:0];
  function [6:0] clz(input [71:0] v); integer i; begin clz = 72; for (i = 0; i < 72; i = i + 1) if (v[i]) clz = 71 - i; end endfunction
  assign lz = clz(acc); assign rs = (acc + (72'sd1 <<< (sh - 1))) >>> sh; assign lt = acc < p;
  always @* begin sat = acc >> sh; if (|sh[6:5] && acc[71]) sat = ~sat + 1; if (sat[71:64] != 0) sat = -72'd1 - {64'b0, a[7:0]}; end
endmodule
