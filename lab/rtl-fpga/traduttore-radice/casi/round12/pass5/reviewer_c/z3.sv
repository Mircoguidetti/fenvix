module z3(input clk, input [7:0] d, input [1:0] a, output logic [7:0] o, output logic [7:0] q);
  logic [7:0] m [0:3];
  for (genvar g = 0; g < 4; g++) begin : l always @(posedge clk) if (d[g]) m[g] = d + g; end
  assign o = m[a];
  always @(posedge clk) q <= m[a];
endmodule
