module t(input clk, input [3:0] a, output logic [3:0] y); function f(input c); f = !c; endfunction wire nc = f(clk); always @(posedge nc) y <= a; endmodule
