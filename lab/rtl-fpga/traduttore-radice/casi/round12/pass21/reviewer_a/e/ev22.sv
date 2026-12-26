module t(input clk, c, input [7:0] a, b, output reg [31:0] g, h);
initial begin g=0; h=0; end
always @(posedge clk) begin: blk reg [7:0] t; t=a; if (c) disable blk; g<=t; end always @(posedge clk) begin : b2 reg [7:0] u; if (c) u=a; h<=u; end
endmodule
