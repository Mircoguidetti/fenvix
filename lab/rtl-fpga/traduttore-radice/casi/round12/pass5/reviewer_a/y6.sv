module y6(input clk, input [1:0] we, input [4:0] a, input d, output [31:0] o);
  logic [1:0][31:0] v;
  always_ff @(posedge clk) if (we[0]) v[0][a] <= d;
  always_ff @(posedge clk) if (we[1]) v[1][a] <= d;
  assign o = v[0]^v[1];
endmodule
