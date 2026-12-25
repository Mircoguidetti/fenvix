typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_t;
module sub1(input a, output y); assign y = ~a; endmodule
module bufz(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module t_clkderiv(input clk, input d, output reg o); reg c2; always @(posedge clk) c2 <= ~c2; wire c3 = c2; reg q; always @(posedge clk) q <= d; always @(posedge c3) o <= q; endmodule
