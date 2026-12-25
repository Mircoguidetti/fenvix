typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_t;
module sub1(input a, output y); assign y = ~a; endmodule
module bufz(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module t_twobit(input clk, input a, b, output [1:0] w); assign w[0] = a; assign w[0] = b; assign w[1] = a; endmodule
