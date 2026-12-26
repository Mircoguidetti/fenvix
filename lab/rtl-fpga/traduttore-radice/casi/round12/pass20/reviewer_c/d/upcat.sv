module c(input [7:0] a, output [0:7] y); assign y = a; endmodule
module t_upcat(input clk, input [7:0] a, output [0:3] h, output [4:1] l); c u(a, {h[2:3], l[2:1], h[0:1], l[4:3]}); endmodule
