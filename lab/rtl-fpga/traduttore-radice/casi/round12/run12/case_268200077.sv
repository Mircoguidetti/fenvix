module case_268200077_c0 #(parameter int P0 = 16'hb479) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function integer f(input integer a, input integer b); f = a + b; endfunction
  localparam real L0 = ((P0 + P0) >= P0);
  localparam W = (P0 & 7) + 1;
  wire [15:0] g;
  assign g = {W{a}} + d;
  reg [((int'(L0 * 3) ** 2)) & 7:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= {P0, a}; z <= d[P0 & 7]; end
  assign y = {$signed(d) < P0} + g;
  assign v = q + (z << 4);
endmodule
module case_268200077(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output reg [7:0] r0, output reg [4:0] r1, output reg [7:0] r2, output reg [12:0] r3);
  case_268200077_c0 u0_0(clk, a, e, y0_0, v0_0);
  always @(posedge clk) begin
    r0 <= e[7:0] / (1'b1 ? e : 8'd3);
    r1 <= {e[7:4], e[3:0]} / (e / 8'd1);
    r2 <= d[7:0] / ~(~d);
    r3 <= (d == 8'd0 ? 8'd0 : d) / (e == 8'd0 ? 8'd0 : e);
  end
endmodule
