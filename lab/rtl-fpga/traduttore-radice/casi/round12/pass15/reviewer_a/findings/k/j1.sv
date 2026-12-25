module t(input clk, input [7:0] a, b, input [2:0] c, output logic [7:0] y, l);
task automatic f(input [7:0] x, input [2:0] n, output [7:0] r);
 logic [7:0] m[4];
 if (n == 0) begin r = x; return; end
 for (int q = 0; q < 4; q++) m[q] = x + 8'(q);
 m[x[1:0]][3:0] = 4'd5;
 r = m[n[1:0]];
endtask
always_comb f(a, c, y);
always_latch if (!clk) f(b, c, l);
endmodule
