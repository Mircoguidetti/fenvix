module t1(input clk, input [15:0] a, output [15:0] y, output logic [15:0] e); fifo #(.STRB('1)) u(clk,a,y); always_ff @(posedge clk) e<=a; endmodule
module fifo #(parameter logic [15:0] STRB = 1)(input clk, input [15:0] a, output logic [15:0] q); always_ff @(posedge clk) q<=a&STRB; endmodule
