module t(input clk, input [7:0] a, b, output logic [7:0] y, l);
task automatic f(input [7:0] x, input [1:0] n, output [7:0] r);
 logic [7:0] m[4];
 if (n == 0) begin r = x; return; end
 for (int q = 0; q < 4; q++) m[q] = x + 8'(q);
 f(m[n], n - 2'd1, r);
endtask
always_comb f(a, b[1:0], y);
always_latch if (!clk) f(b, a[1:0], l);
endmodule
