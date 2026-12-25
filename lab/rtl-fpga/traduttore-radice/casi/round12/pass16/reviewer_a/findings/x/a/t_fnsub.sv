typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_t;
module sub1(input a, output y); assign y = ~a; endmodule
module bufz(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module t_fnsub(input clk, input [7:0] a, output logic [7:0] o); function [7:0] f(input [7:0] x); integer i; begin f = 0; for (i = 0; i < 8; i = i + 1) f[7-i] = x[i]; end endfunction always @(posedge clk) o <= f(a) ^ f(o); endmodule
