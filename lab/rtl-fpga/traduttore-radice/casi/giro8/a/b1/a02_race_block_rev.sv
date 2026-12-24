module a02_race_block_rev(input clk, input [7:0] d, output reg [7:0] a, output reg [7:0] c);
always @(posedge clk) c = a;
always @(posedge clk) a = d + 1;
endmodule
