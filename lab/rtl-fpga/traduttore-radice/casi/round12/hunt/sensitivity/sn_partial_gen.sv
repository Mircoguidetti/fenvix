module sn_partial_gen(input clk, input [7:0] a, b, output [7:0] y);
  logic [7:0] x [0:4]; assign x[0] = a; for (genvar i = 0; i < 4; i++) begin : g always @* begin x[i + 1] = x[i] + (b[i] ? 8'd3 : 8'd7); end end assign y = x[4];
endmodule
