module i #(parameter P = 1)(output [15:0] v); assign v = P; endmodule
module t_un3(input clk, input a, output [15:0] o); localparam [7:0] K = 200; i #(K + 8'd100) x(o); endmodule
