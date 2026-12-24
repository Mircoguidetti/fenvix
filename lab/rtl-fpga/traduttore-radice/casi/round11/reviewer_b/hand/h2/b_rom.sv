//C clk=2
module b_rom(input clk, input [3:0] a, output reg [15:0] q, output [15:0] w); reg [15:0] rom [0:15]; integer i; initial begin for (i = 0; i < 16; i = i + 1) rom[i] = i * i * 257 + 3; rom[7] = 16'hdead; end always @(posedge clk) q <= rom[a]; assign w = rom[~a]; endmodule
