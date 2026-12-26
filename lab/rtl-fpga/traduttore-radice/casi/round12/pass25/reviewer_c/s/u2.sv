module top(input clk, input x, input [7:0] d, output reg [7:0] q, r, output [7:0] w);
  integer i;
  reg [7:0] m [0:3];
  always @(posedge clk) for (i = 0; i < 4; i = i + 1) m[i] <= d + i;
  always @(posedge clk) begin q = 0; for (i = 0; i < 4; i = i + 1) q = q + m[i]; end
  task t(input [7:0] a, output [7:0] b); integer k; begin b = 0; for (k = 0; k < 8; k = k + 1) b[k] = a[7-k]; end endtask
  always @(posedge clk) t(d, r);
  reg [7:0] w1; always @* t(q, w1); assign w = w1;
endmodule
