module case_268200230_c0 #(parameter signed [1:0] P0 = 16'shb8f6, parameter bit [3:0] P1 = 5'sh1e) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic int f(input int a, input int b); int s, i; begin s = 0; unique if ((a & 1) == 1) s = 1; else if ((b & 1) == 1) s = 2; else s = 4; f = s; end endfunction
  localparam [0:0] L0 = ((P0 >= P1) << 1);
  localparam W = (L0 & 7) + 1;
  wire [15:0] g;
  generate case ((5'sh2 ^ P0)) 33'sh54dfc4a8: assign g = d + 2; 3'sh1: assign g = d ^ 5; default: assign g = d - 3; endcase endgenerate
  reg [W-1:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= {2{L0}} ^ d; z <= f(d, L0); end
  assign y = {L0 ? d : 3} + g;
  assign v = q + (z << 4);
endmodule
module case_268200230(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output reg [8:0] r0, output reg [7:0] r1, output reg [7:0] r2, output reg [8:0] r3);
  case_268200230_c0 u0_0(clk, a, d, y0_0, v0_0);
  always @(posedge clk) begin
    r0 <= (d ^ 8'd0) / (e / 8'd1);
    r1 <= ~(~d) / (8'hff & e);
    r2 <= $signed((8'hff & e)) / $signed({e[7:4], e[3:0]});
    r3 <= d[7:0] / e[7:0];
  end
endmodule
