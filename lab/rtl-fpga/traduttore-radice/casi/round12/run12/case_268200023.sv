module case_268200023_c0 #(parameter signed P0 = 4) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function integer f(input integer a, input integer b); f = a + b; endfunction
  localparam [0:0] L0 = 5'h12;
  localparam W = (P0 & 7) + 1;
  wire [15:0] g;
  generate if (^(P0)) assign g = d + 1; else assign g = ~d; endgenerate
  reg [((1'sh1 < 7)) ? 5 : 2:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= P0 ? d : 3; z <= ^(P0); end
  assign y = {d > P0} + g;
  assign v = q + (z << 4);
endmodule
module case_268200023_c1 #(parameter P0 = 0, parameter shortreal P1 = 16777217.0, P2 = 4) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic int f(input int a, input int b); int s, i; begin s = 0; if (a > b) s = a - b; else if (a == 3) s = 9; f = s; end endfunction
  localparam signed [9:0] L0 = P0;
  localparam W = (L0 & 7) + 1;
  wire [15:0] g;
  assign g = {W{a}} + d;
  reg [W-1:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= d * (P1 > 1.5); z <= {L0, a}; end
  assign y = {d + L0} + g;
  assign v = {q, z};
endmodule
module case_268200023(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y0_1, output [40:0] v0_1, output [40:0] y1_0, output [40:0] v1_0, output [40:0] y1_1, output [40:0] v1_1, output reg [4:0] r0, output reg [4:0] r1, output reg [7:0] r2, output reg [4:0] r3);
  case_268200023_c0 u0_0(clk, a, e, y0_0, v0_0);
  case_268200023_c0 u0_1(clk, a, e, y0_1, v0_1);
  case_268200023_c1 #(3'h3, 2.5, 8'shf0) u1_0(clk, a, e, y1_0, v1_0);
  case_268200023_c1 u1_1(clk, a, e, y1_1, v1_1); defparam u1_1.P0 = '0; defparam u1_1.P2 = 33'h1d1daf4b9;
  always @(posedge clk) begin
    r0 <= $signed({d[7:4], d[3:0]}) / $signed((d / 8'd1));
    r1 <= {a, (1'b1 ? d : 8'd3) / (d ^ 8'd0)};
    r2 <= (d | 8'h0) / (d * 8'd1);
    r3 <= {a, (e << 0) / e[7:0]};
  end
endmodule
