typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_t;
module sub1(input a, output y); assign y = ~a; endmodule
module bufz(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module t_two(input clk, input a, b, output w); sub1 u1(.a(a), .y(w)); sub1 u2(.a(b), .y(w)); endmodule
