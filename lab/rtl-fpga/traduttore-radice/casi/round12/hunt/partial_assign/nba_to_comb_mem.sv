module nba_to_comb_mem(input clk, input [7:0] d, input [1:0] a, output logic [7:0] y);
  logic [7:0] m [0:3];
  always_comb begin for (int i = 0; i < 4; i++) m[i] = d + 8'(i); m[a] = ~d; y = m[~a]; end
endmodule
