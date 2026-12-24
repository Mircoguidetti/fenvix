module w1(input clk, input [71:0] d, input [2:0] n, input [6:0] a, output reg [71:0] q);
  // two processes, one register; the one with the loop reads what the other writes
  integer i;
  reg [71:0] r;
  always @(posedge clk) for (i = 0; i < n; i = i + 1) q[(i * 8 + a) % 72] <= r[i] ^ q[i*8 + a[2:0]];
  always @(posedge clk) r <= d;
endmodule
