module top(input clk, input x, input [3:0] d, output logic [7:0] q);
  always_ff @(posedge clk) for (int i = 0; i < 4; i++) begin static int n = 0; if (d[i]) n = n + 1; q <= n[7:0]; end
endmodule
