module t(input clk, input en, input [3:0] a, input [7:0] d, output reg [7:0] q); // clock gate, enable held in an array
reg l [0:1]; always_latch if(!clk) l[0]=en; wire g=clk&l[0]; reg [7:0] m [0:15]; always @(posedge g) begin m[a]<=d; q<=m[a^1]; end always_comb l[1]=1; endmodule
