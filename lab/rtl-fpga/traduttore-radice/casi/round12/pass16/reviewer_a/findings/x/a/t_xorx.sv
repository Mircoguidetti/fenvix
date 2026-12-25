typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_t;
module sub1(input a, output y); assign y = ~a; endmodule
module bufz(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module t_xorx(input clk, input [3:0] s, output reg o); always @(posedge clk) if (^s === 1'bx) o <= 1; else o <= 0; endmodule
