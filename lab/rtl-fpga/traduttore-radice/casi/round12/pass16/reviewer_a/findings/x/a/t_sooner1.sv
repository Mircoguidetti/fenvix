typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_t;
module sub1(input a, output y); assign y = ~a; endmodule
module bufz(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module t_sooner1(input clk, input [7:0] a, output reg [7:0] o); reg c; integer i; always @* begin c = 0; for (i = 0; i < 8; i = i + 1) begin o[i] = a[i] ^ c; c = a[i] & c | a[i]; end end endmodule
