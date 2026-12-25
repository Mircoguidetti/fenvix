typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_t;
module sub1(input a, output y); assign y = ~a; endmodule
module bufz(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module t_sooner2(input clk, input [7:0] a, input s, output reg [7:0] o); reg [7:0] t; always @* begin if (s) begin t = a + 1; o = t; end else begin o = a; t = 0; end end endmodule
