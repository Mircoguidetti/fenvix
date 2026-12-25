module sub1(input i, output o); assign i = 1'b1; assign o = i; endmodule
module t_e15(input clk, input a, output y); wire w; sub1 u(w, y); endmodule //SIM a=0;a=1 -> y
