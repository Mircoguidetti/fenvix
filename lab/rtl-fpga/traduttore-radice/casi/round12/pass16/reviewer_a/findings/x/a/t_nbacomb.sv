typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_t;
module sub1(input a, output y); assign y = ~a; endmodule
module bufz(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module t_nbacomb(input clk, input a, en, output reg o); reg q; always @* if (!clk) q <= en; wire g = clk & q; always @(posedge g) o <= a; endmodule
