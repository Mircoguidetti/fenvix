//C clk=2
module b_combmem(input clk, input [2:0] a, input [2:0] b, input [7:0] d, output reg [7:0] y, output [7:0] z); reg [7:0] t [0:7]; always @* begin for (int i = 0; i < 8; i++) t[i] = d + i; t[a] = 8'hff; y = t[b]; end assign z = t[3]; endmodule
