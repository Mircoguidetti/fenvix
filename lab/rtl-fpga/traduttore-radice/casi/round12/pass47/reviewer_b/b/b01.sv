`timescale 1ns/1ps
// old style: #1 delays, internal tristate bus, gates, defparam, supply, UDP, specify
primitive mx (o, s, a, b); output o; input s, a, b; table 0 1 ? : 1; 0 0 ? : 0; 1 ? 1 : 1; 1 ? 0 : 0; x 0 0 : 0; x 1 1 : 1; endtable endprimitive
module drv (inout [7:0] bus, input en, input [7:0] d, output [7:0] q); assign bus = en ? d : 8'bz; assign q = bus; endmodule
module cnt (ck, rn, en, q); parameter W = 4; parameter STEP = 1; input ck, rn, en; output [W-1:0] q; reg [W-1:0] q; always @(posedge ck or negedge rn) if (!rn) q <= #1 {W{1'b0}}; else if (en) q <= #1 q + STEP; specify (ck => q) = 1; endspecify endmodule
module b01 (input ck, input rn, input [2:0] sel, input [7:0] a, b, output [7:0] y, q0, q1, output [5:0] c, output o1, o2, output [3:0] g);
  wire [7:0] bus; supply0 gnd; supply1 vdd; wire [1:0] s;
  decode u0 (.a(sel[1:0]), .y(g));
  drv d0 (.bus(bus), .en(g[0]), .d(a), .q(q0)), d1 (.bus(bus), .en(g[1]), .d(b), .q(q1)), d2 (bus, g[2], a ^ b, ), d3 (bus, g[3], {c, 2'b01}, );
  assign y = bus;
  cnt c0 (ck, rn, sel[2], c); defparam c0.W = 6; defparam c0.STEP = 3;
  mx m (o1, sel[0], a[0], b[0]);
  nand #(1) n0 (s[0], a[1], b[1], vdd); xor n1 (s[1], s[0], gnd, a[2]); bufif1 n2 (o2, s[1], sel[1]); bufif0 n3 (o2, a[3], sel[1]);
endmodule
module decode (input [1:0] a, output reg [3:0] y); always @(a) begin y = 0; case (1'b1) a == 0: y[0] = 1; a == 2'd1: y[1] = 1; a == 2'd2: y[2] = 1; default: y[3] = 1; endcase end endmodule
