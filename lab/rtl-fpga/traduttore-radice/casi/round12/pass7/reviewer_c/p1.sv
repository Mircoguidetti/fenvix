module p1(input clk, input rst, input [2047:0] a, output logic [4095:0] q);
  always_ff @(posedge clk) for (int i = 0; i < 2048; i++) q[i] <= a[i] ^ rst;
  always_ff @(posedge clk) for (int i = 0; i < 2048; i++) q[i+2048] <= a[i] & rst;
endmodule
