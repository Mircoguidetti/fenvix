//# defnt
`default_nettype none
module t(input wire clk, input wire [7:0] a, output wire [7:0] o); wire w; assign w = a[0]; assign o = {8{w}}; endmodule
`default_nettype wire
