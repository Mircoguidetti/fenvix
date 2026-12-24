module z1(input clk, input [3:0] d, output [3:0] o);
  logic [3:0] v;
  for (genvar g = 0; g < 4; g++) begin : l always @(posedge clk) v[g] = d[g]; end
  assign o = ~v;
endmodule
