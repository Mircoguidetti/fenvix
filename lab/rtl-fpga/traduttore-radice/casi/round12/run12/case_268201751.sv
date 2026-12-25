module case_268201751_c0 #(parameter P0 = 8'shff) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function integer f(input integer a, input integer b); f = a + b; endfunction
  localparam signed [0:0] L0 = int'(P0);
  localparam W = (P0 & 7) + 1;
  reg [15:0] g;
  genvar i; generate for (i = 0; i < 16; i = i + 1) begin : b if (i < (P0 & 15)) always @(posedge clk) g[i] <= d[i % 8]; else always @(posedge clk) g[i] <= d[0] ^ a; end endgenerate
  reg [W-1:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= {P0, a}; z <= {P0, a}; end
  assign y = {d > P0} + g;
  assign v = q + (z << 4);
endmodule
module case_268201751(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y0_1, output [40:0] v0_1, output [40:0] y0_2, output [40:0] v0_2, output reg [4:0] r0, output reg [4:0] r1, output reg [7:0] r2, output reg [12:0] r3);
  case_268201751_c0 u0_0(clk, a, e, y0_0, v0_0);
  case_268201751_c0 u0_1(clk, a, d ^ e, y0_1, v0_1);
  case_268201751_c0 #(.P0(8'shfa)) u0_2(clk, a, e, y0_2, v0_2);
  always @(posedge clk) begin
    r0 <= (d / ~(~d)) + e;
    r1 <= (d ^ 8'd0) / e;
    r2 <= (d ^ 8'd0) / (d * 8'd1);
    r3 <= {a, {e[7:4], e[3:0]} / (e + 8'd0)};
  end
endmodule
