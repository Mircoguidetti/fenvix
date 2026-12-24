module k04_never_written(input clk, input [3:0] d, output reg [3:0] q); reg [3:0] k = 4'd5; reg z = 1; always @(posedge clk) q <= z ? d ^ k : k; endmodule
