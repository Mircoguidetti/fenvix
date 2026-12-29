`default_nettype none
module t(input wire clk, input wire [7:0] d, output reg [7:0] q); always @(posedge clk) q <= d; endmodule
`default_nettype wire
