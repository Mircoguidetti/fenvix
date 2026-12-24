//C clk=2
module f_clkbus(input [3:0] ck, input clk, input [3:0] d, output reg [3:0] a, output reg [3:0] b); always @(posedge ck[2]) a <= d; always @(posedge clk) b <= a; endmodule
