module case_268201760_c0 #(parameter int P0 = '1) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function integer f(input integer a, input integer b); f = a + b; endfunction
  localparam int L0 = (6 % |(P0));
  localparam L1 = L0;
  localparam W = (P0 & 7) + 1;
  wire [15:0] g;
  assign g = {W{a}} + d;
  reg [W-1:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= (1'h0 ? L0 : L1); z <= d[P0 & 7]; end
  assign y = {d > P0} + g;
  assign v = q + (z << 4);
endmodule
module case_268201760_c1 #(parameter shortreal P0 = 16777217.0, parameter [0:0] P1 = 3'sh3) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function integer f(input integer a, input integer b); integer s, i; begin  case (a & 3) 0: s = b; 1: s = s + 1; default: s = 5; endcase f = s; end endfunction
  localparam L0 = P1;
  localparam W = (L0 & 7) + 1;
  wire [15:0] g;
  assign g = {W{a}} + d;
  reg [(L0) & 7:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= {2{L0}} ^ d; z <= f(d, L0); end
  assign y = {$signed(d) < L0} + g;
  assign v = q + (z << 4);
endmodule
module case_268201760(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y0_1, output [40:0] v0_1, output [40:0] y0_2, output [40:0] v0_2, output [40:0] y1_0, output [40:0] v1_0, output [40:0] y1_1, output [40:0] v1_1, output [40:0] y1_2, output [40:0] v1_2, output reg [7:0] r0, output reg [4:0] r1, output reg [4:0] r2, output reg [12:0] r3);
  case_268201760_c0 u0_0(clk, a, e, y0_0, v0_0);
  case_268201760_c0 u0_1(clk, a, e, y0_1, v0_1); defparam u0_1.P0 = -1;
  case_268201760_c0 #(.P0(16'sh408d)) u0_2(clk, a, d, y0_2, v0_2);
  case_268201760_c1 u1_0(clk, a, d ^ e, y1_0, v1_0); defparam u1_0.P0 = 0.7; defparam u1_0.P1 = 7;
  case_268201760_c1 #(0.1, 8'shc1) u1_1(clk, a, d ^ e, y1_1, v1_1);
  case_268201760_c1 #(3.49) u1_2(clk, a, d ^ e, y1_2, v1_2);
  always @(posedge clk) begin
    r0 <= (e / {e[7:4], e[3:0]}) + e;
    r1 <= ((e + 8'd0) / (1'b1 ? e : 8'd3)) + e;
    r2 <= d / (e | 8'h0);
    r3 <= {a, ~(~d) / (d * 8'd1)};
  end
endmodule
