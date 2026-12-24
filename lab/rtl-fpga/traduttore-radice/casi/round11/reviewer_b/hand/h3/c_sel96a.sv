//C clk=2
module c_sel96a(input clk, input [95:0] a, input [3:0] s, output reg [7:0] y); always @(posedge clk) y <= a[8*s +: 8]; endmodule
