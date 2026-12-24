module uc13(input clk, input a, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
always @(posedge clk) q <= (3'd7 + 3'd1)'(d);
endmodule
