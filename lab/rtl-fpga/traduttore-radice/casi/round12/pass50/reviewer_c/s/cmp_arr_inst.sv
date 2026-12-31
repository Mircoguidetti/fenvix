module fa (input logic a, b, c, output logic s, o); assign {o, s} = a + b + c; endmodule
module cmp_arr_inst (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [16:0] c; assign c[0] = v; fa u [15:0] (.a(d), .b(e), .c(c[15:0]), .s(y), .o(c[16:1]));
endmodule
