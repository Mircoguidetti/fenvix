module t(input clk, input sel, input [7:0] x, output reg [7:0] q, p);
  task spread(input sel, input [7:0] x, output [7:0] y);
    integer i;
    if (sel) y = x; else for (i = 0; i < 8; i = i + 2) y[i] = x[i];
  endtask
  initial begin q = 0; p = 0; end
  always @(posedge clk) spread(sel, x, q);
  always @(posedge clk) if (sel) p <= x; else begin p[0] <= x[0]; p[2] <= x[2]; p[4] <= x[4]; p[6] <= x[6]; end
endmodule
