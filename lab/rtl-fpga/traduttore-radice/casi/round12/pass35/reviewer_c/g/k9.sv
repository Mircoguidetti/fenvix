module t(input clk, input [3:0] a, output logic [3:0] y); let mx(p, q) = p > q ? p : q; always @(posedge clk) y <= mx(a, y); endmodule
