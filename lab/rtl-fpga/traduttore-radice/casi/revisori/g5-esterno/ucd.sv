`unconnected_drive pull1
module sub(input clk, input a, input [3:0] b, output reg y, output reg [3:0] z); always @(posedge clk) begin y <= a; z <= b; end endmodule
`nounconnected_drive
module q(input clk, input d, output y, output [3:0] z, output reg k);
 sub s(.clk(clk), .y(y), .z(z));
 always @(posedge clk) k <= d;
endmodule
