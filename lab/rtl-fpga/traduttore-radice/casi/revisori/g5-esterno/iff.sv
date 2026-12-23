module q(input clk, input en, input [3:0] d, output reg [3:0] y = 4'd5);
 always @(posedge clk iff en) y <= d;
endmodule
