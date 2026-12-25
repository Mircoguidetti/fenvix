module sub #(parameter P = 1)(output [7:0] y); assign y = P; endmodule
module other(output [7:0] y); sub #(1'b1) u(y); endmodule   // nobody uses it
module t_f7(input a, output y); assign y = a; endmodule
