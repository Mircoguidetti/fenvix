module a01_race_block(input clk, input [7:0] d, output reg [7:0] a, output reg [7:0] c);
always @(posedge clk) a = d + 1;
always @(posedge clk) c = a;
endmodule
