module i #(parameter P = 1)(output [15:0] v, w); assign v = P + 1; assign w = -P; endmodule
module t_un5(input clk, input a, output [31:0] o); localparam [3:0] T [2] = '{4'd15, 4'd1}; i #(T[0]) x(o[15:0], o[31:16]); endmodule
