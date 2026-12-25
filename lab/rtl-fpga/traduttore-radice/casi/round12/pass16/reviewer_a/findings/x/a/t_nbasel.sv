typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_t;
module sub1(input a, output y); assign y = ~a; endmodule
module bufz(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module t_nbasel(input clk, input [3:0] a, input [1:0] s, output reg [3:0] o, output reg p); always @(*) begin o <= 0; o[s] <= 1; p <= o[a[1:0]]; end endmodule
