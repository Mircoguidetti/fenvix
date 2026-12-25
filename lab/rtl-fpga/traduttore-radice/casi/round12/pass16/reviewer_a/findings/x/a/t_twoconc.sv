typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_t;
module sub1(input a, output y); assign y = ~a; endmodule
module bufz(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module t_twoconc(input clk, input a, b, output w, v); assign {w, v} = {a, b}; assign w = b; endmodule
