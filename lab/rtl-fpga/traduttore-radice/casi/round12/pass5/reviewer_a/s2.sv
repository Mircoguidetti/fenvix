module s2(input clk, input [3:0] we, input [4:0] a, input d, output [31:0] o);
  logic [3:0][31:0] v;
  for (genvar g=0; g<4; g++) always_ff @(posedge clk) if (we[g]) v[g][a] <= d;
  assign o = v[0]^v[1]^v[2]^v[3];
endmodule
