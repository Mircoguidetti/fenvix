module t(input clk, c, input [7:0] a, b, output reg [31:0] g, h);
initial begin g=0; h=0; end
reg [15:0] sr=1; always @(posedge clk) sr<={sr[14:0],sr[15]^sr[13]^sr[12]^sr[10]^a[0]}; always @* begin g=sr; h=^sr; end
endmodule
