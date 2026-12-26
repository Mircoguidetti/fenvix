interface b; logic [7:0] a; modport m(output .x(a[3:0]), output .y(a[7:4])); modport s(input a); endinterface
module c(b.m i, input [3:0] d); assign i.x = d; assign i.y = ~d; endmodule
module t_modex(input clk, input [3:0] a, output [7:0] o); b i(); c u(i, a); assign o = i.a; endmodule
