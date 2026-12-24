//C clk=2
module b_procassign(input clk, input clr, input [3:0] a, output reg [3:0] y); always @(clr) if (clr) assign y = 0; else deassign y; always @(posedge clk) y <= a; endmodule
