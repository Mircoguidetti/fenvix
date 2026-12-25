module case_268201049_c0 #(parameter P0 = 16'h789f) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function integer f(input integer a, input integer b); f = a + b; endfunction
  localparam L0 = ((P0 % P0) > P0);
  localparam L1 = (-(L0) | P0);
  localparam W = (L1 & 7) + 1;
  wire [15:0] g;
  generate if ($bits(L1)) assign g = d + 1; else assign g = ~d; endgenerate
  reg [(L0) & 7:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= $signed(d) < P0; z <= L1 ? d : 3; end
  assign y = {d > P0} + g;
  assign v = q + (z << 4);
endmodule
module case_268201049_c1 #(parameter logic signed [7:0] P0 = 6, P1 = 7) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic integer f(input integer a, input integer b); integer s, i; begin  if (a > b) s = a - b; else if (a == 3) s = 9; f = s; end endfunction
  localparam signed L0 = ((P1 == 0) & (1 >= P1));
  localparam W = (P0 & 7) + 1;
  wire [15:0] g;
  generate case (P0) 33'sh25bb3353: assign g = d + 2; 33'sh9761e39d: assign g = d ^ 5; default: assign g = d - 3; endcase endgenerate
  reg [((L0 + P1)) ? 5 : 2:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= d > L0; z <= {P0, a}; end
  assign y = {P0 ? d : 3} + g;
  assign v = {q, z};
endmodule
module case_268201049(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y1_0, output [40:0] v1_0, output [40:0] y1_1, output [40:0] v1_1, output [40:0] y1_2, output [40:0] v1_2, output reg [7:0] r0, output reg [4:0] r1, output reg [7:0] r2, output reg [7:0] r3);
  case_268201049_c0 u0_0(clk, a, d ^ e, y0_0, v0_0);
  case_268201049_c1 #(3'sh3) u1_0(clk, a, d ^ e, y1_0, v1_0);
  case_268201049_c1 #(.P1(3)) u1_1(clk, a, d ^ e, y1_1, v1_1);
  case_268201049_c1 #(.P0(16'h6a08), .P1(4'h5)) u1_2(clk, a, e, y1_2, v1_2);
  always @(posedge clk) begin
    r0 <= (d | 8'h0) / (e * 8'd1);
    r1 <= (d + 8'd0) / e;
    r2 <= ({e[7:4], e[3:0]} / (e / 8'd1)) + e;
    r3 <= (8'hff & e) / (e + 8'd0);
  end
endmodule
