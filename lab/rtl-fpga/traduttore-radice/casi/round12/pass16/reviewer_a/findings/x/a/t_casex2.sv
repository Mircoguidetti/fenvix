typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_t;
module sub1(input a, output y); assign y = ~a; endmodule
module bufz(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module t_casex2(input clk, input [3:0] s, output reg [1:0] o); always @(posedge clk) case (s) 4'b1xxx: o <= 1; default: o <= 0; endcase endmodule
