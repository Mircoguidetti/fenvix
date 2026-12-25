typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_t;
module sub1(input a, output y); assign y = ~a; endmodule
module bufz(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module t_strp(input clk, input a, output reg o); parameter MODE = "max"; generate if (MODE == "max") always @(posedge clk) o <= a; else always @(posedge clk) o <= ~a; endgenerate endmodule
