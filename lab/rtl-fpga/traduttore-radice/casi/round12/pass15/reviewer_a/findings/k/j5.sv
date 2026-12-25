module t(input clk, input [7:0] a, b, input [2:0] c, output logic [7:0] y, z, l);
task automatic f(input [7:0] x, input [2:0] n, output [7:0] r);
 logic [7:0] m[4];
 if (n == 0) begin r = x; return; end
 m[0] = x; m[1] = ~x; m[2] = x + 1; m[3] = x - 1;
 r = m[n[1:0]]; if (n[2]) begin m[n[1:0]] = r; r = m[x[1:0]]; end
endtask
always_comb f(a, c, y);
always_comb f(b, c, z);
always_latch if (!clk) f(b, c, l);
endmodule
