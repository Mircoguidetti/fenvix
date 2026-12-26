module c(input [0:7] a, output [0:7] y); assign y[0:3] = a[4:7]; assign y[4:7] = ~a[0:3]; endmodule
module t_up1(input clk, input [7:0] a, output [7:0] o, p); c u(a, o); c v(.a({a[3:0], a[7:4]}), .y(p)); endmodule
