module D4_latchram #(parameter N=1024)(input clk, input [9:0] a, input [31:0] d, input [3:0] we, output [31:0] q);
  logic [31:0] m [0:N-1];
  for (genvar g = 0; g < 4; g++) begin : l
    always_latch if (clk & we[g]) m[a][8*g +: 8] = d[8*g +: 8];
  end
  assign q = m[a];
endmodule
