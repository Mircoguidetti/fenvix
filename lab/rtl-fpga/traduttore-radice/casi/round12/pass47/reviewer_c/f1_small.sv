module f1_small (input logic clk, input logic [127:0] a, output logic [127:0] q);
  logic [127:0] m [4];
  always_comb begin m[0] = a; for (int i = 1; i < 4; i++) m[i] = m[i-1] + 128'd1; end
  always_ff @(posedge clk) q <= m[3];
endmodule
