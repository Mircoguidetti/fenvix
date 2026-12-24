module caso_602121_c0 #(parameter shortreal P0 = 4) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function integer f(input integer a, input integer b); integer s, i; begin s = 3; if (a > b) s = a - b; else if (a == 3) s = 9; f = s; end endfunction
  localparam logic signed [5:0] L0 = ($rtoi(P0) ** 2);
  localparam W = (L0 & 7) + 1;
  wire [15:0] g;
  generate case (L0) 3'bx1: assign g = d + 2; 4'he: assign g = d ^ 5; default: assign g = d - 3; endcase endgenerate
  reg [(($rtoi(P0) & L0)) ? 5 : 2:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= d * L0; z <= L0 ? d : 3; end
  assign y = {$signed(d) < L0} + g;
  assign v = q + (z << 4);
endmodule
module caso_602121_c1 #(parameter int P0 = 4, P1 = '0, parameter shortreal P2 = 3.49) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic int f(input int a, input int b); int s, i; begin s = 0; i = a; while (i > 1) begin i = i >> 1; s = s + 1; end f = s; end endfunction
  localparam integer L0 = $bits(P0);
  localparam integer L1 = (L0 ** 3);
  localparam integer L2 = 5'sh1b;
  localparam W = (L2 & 7) + 1;
  wire [15:0] g;
  generate if (L2 == L1) assign g = d + 1; else assign g = ~d; endgenerate
  reg [W-1:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= d + L2; z <= d > L1; end
  assign y = {L2 ? d : 3} + g;
  assign v = q + (z << 4);
endmodule
module caso_602121(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y0_1, output [40:0] v0_1, output [40:0] y0_2, output [40:0] v0_2, output [40:0] y1_0, output [40:0] v1_0, output [40:0] y1_1, output [40:0] v1_1, output [40:0] y1_2, output [40:0] v1_2, output reg [8:0] r0, output reg [12:0] r1, output reg [8:0] r2, output reg [7:0] r3);
  caso_602121_c0 #(0.1) u0_0(clk, a, e, y0_0, v0_0);
  caso_602121_c0 #(.P0(1.0)) u0_1(clk, a, e, y0_1, v0_1);
  caso_602121_c0 u0_2(clk, a, d, y0_2, v0_2);
  caso_602121_c1 #(.P0(7), .P1(8'hc8), .P2(4)) u1_0(clk, a, d ^ e, y1_0, v1_0);
  caso_602121_c1 #(33'shc5a4418, 1'h1, 1.0) u1_1(clk, a, e, y1_1, v1_1);
  caso_602121_c1 #(.P0(16'h315a), .P1(4), .P2(3.49)) u1_2(clk, a, e, y1_2, v1_2);
  always @(posedge clk) begin
    r0 <= ((d << 0) / (d == 8'd0 ? 8'd0 : d)) + e;
    r1 <= (d[7:0] / (e == 8'd0 ? 8'd0 : e)) + e;
    r2 <= ~(~d) / d[7:0];
    r3 <= $signed((d + 8'd0)) / $signed(~(~e));
  end
endmodule
