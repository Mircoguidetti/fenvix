`define SENS q or p
module ls(input clk, input [3:0] a, b, input p, q, output reg [3:0] y, z, w, u, v);
  parameter P = 1; wire bypass = 1'b1; localparam L=3; supply0 gnd; wire k; assign k = 1'b0; reg ini = 1;
  always @(bypass) if (bypass) y = 4'd6; else y = a;
  always @(P) z = a;
  always @(P or a) w = a + b;
  always @(`SENS) u = p + q;
  always @(gnd or k or ini) v = k ? a : b;
endmodule
