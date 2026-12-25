typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_t;
module sub1(input a, output y); assign y = ~a; endmodule
module bufz(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module t_nbacomb2(input clk, input a, b, output reg o, output reg p); reg q; always @(*) q <= a & b; always @(posedge clk) o <= q; always @(*) p <= q ^ a; endmodule
