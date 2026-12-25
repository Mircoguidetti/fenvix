module case_268201184_c0 #(parameter P0 = 4, parameter shortreal P1 = 2.5) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic int f(input int a, input int b); int s, i; begin s = a; unique if ((a & 1) == 1) s = 1; else if ((b & 1) == 1) s = 2; else s = 4; f = s; end endfunction
  localparam real L0 = (int'(P1 * 3) ? (int'(P1 * 3) | P0) : 9'(int'(P1 * 3)));
  localparam shortint L1 = ((int'(P1 * 3) ? 8 : $rtoi(L0)) >> 2);
  localparam L2 = ((L1 ? P0 : 1'h1) >> 3);
  localparam W = (int'(P1 * 3) & 7) + 1;
  wire [15:0] g;
  generate case (int'(P1 * 3)) 2'sh2: assign g = d + 2; 16'shec11: assign g = d ^ 5; default: assign g = d - 3; endcase endgenerate
  reg [((4 / 8)) & 7:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= f(d, int'(P1 * 3)); z <= {2{int'(P1 * 3)}} ^ d; end
  assign y = {int'(P1 * 3) ? d : 3} + g;
  assign v = q + (z << 4);
endmodule
module case_268201184_c1 #(P0 = 9, parameter [7:0] P1 = 8) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic integer f(input integer a, input integer b); integer s, i; begin s = 0; case (a & 3) 0: s = b; 1: s = s + 1; 2: s = 7; endcase f = s; end endfunction
  localparam bit [2:0] L0 = ((P0 && P0) > (P1 == 33'h723e4a45));
  localparam shortint L1 = -((P0 & L0));
  localparam W = (P1 & 7) + 1;
  wire [15:0] g;
  generate if ((5 >>> 3)) assign g = d + 1; else assign g = ~d; endgenerate
  reg [W-1:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= {2{P1}} ^ d; z <= {P1, a}; end
  assign y = {d > P0} + g;
  assign v = q + (z << 4);
endmodule
module case_268201184(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y0_1, output [40:0] v0_1, output [40:0] y0_2, output [40:0] v0_2, output [40:0] y1_0, output [40:0] v1_0, output [40:0] y1_1, output [40:0] v1_1, output reg [12:0] r0, output reg [4:0] r1, output reg [8:0] r2, output reg [4:0] r3);
  case_268201184_c0 u0_0(clk, a, d ^ e, y0_0, v0_0);
  case_268201184_c0 u0_1(clk, a, e, y0_1, v0_1);
  case_268201184_c0 #(.P0(3), .P1(3.49)) u0_2(clk, a, d, y0_2, v0_2);
  case_268201184_c1 u1_0(clk, a, d, y1_0, v1_0); defparam u1_0.P0 = '1;
  case_268201184_c1 u1_1(clk, a, d ^ e, y1_1, v1_1);
  always @(posedge clk) begin
    r0 <= (e[7:0] / (e == 8'd0 ? 8'd0 : e)) + e;
    r1 <= {d[7:4], d[3:0]} / e;
    r2 <= {a, (d * 8'd1) / ~(~d)};
    r3 <= {a, (e | 8'h0) / (e << 0)};
  end
endmodule
