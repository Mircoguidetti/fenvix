typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_t;
module sub1(input a, output y); assign y = ~a; endmodule
module bufz(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module t_bus(input clk, input a, b, ea, eb, output o); wire w; bufz u1(a, ea, w); bufz u2(b, eb, w); assign o = w; endmodule
