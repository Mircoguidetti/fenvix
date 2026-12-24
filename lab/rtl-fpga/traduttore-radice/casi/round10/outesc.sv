module outesc(input clk, input [7:0] d, output reg [7:0] \y//z , output [7:0] \y//w );
 always @(posedge clk) \y//z <= d; assign \y//w = \y//z +1;
endmodule
