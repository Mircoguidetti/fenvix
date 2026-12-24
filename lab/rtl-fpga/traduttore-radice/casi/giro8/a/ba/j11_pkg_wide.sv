package p; localparam logic [7:0] ADD = 8'hC6; endpackage
module j11_pkg_wide(input clk, input [7:0] a, output reg [15:0] q); wire [15:0] t = p::ADD; always_ff @(posedge clk) q <= t + a; endmodule
