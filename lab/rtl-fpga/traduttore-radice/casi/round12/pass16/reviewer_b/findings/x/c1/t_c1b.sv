module t_c1b(input clk, input [3:0] a, output reg [3:0] id); parameter ID = 7; always_comb id = ID; endmodule //S clk=0,a=1;clk=1 //O id //W 7 7
