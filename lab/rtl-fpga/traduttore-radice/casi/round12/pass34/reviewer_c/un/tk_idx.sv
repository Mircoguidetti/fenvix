module t(input clk, input [3:0] a, output [3:0] q);
task automatic tt(output [3:0] y); endtask logic [3:0] n; always_comb tt(n);
assign q = a[n];
endmodule
