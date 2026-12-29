module rr(input [3:0] i, output [3:0] o); assign o = i; endmodule
module t(input clk, input [3:0] a, output [3:0] q);
task automatic tt(output [3:0] y); endtask logic [3:0] n; always_comb tt(n);
rr u9(n, q);
endmodule
