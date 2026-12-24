module index_shared(input clk, input [3:0] a, output reg [3:0] q, output reg [3:0] w);
  integer k;
  always @(posedge clk) for (k = 0; k < 4; k = k + 1) q[k] <= a[3 - k];
  always @* for (k = 0; k < 4; k = k + 1) w[k] = a[k] ^ q[3 - k];
endmodule
