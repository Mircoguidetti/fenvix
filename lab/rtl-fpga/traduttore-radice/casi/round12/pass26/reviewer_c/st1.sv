module st1(input clk, input [15:0] a, output logic [15:0] y, output [15:0] e);
localparam logic [15:0] B = 16'h100; localparam logic signed [15:0] O = -64; typedef logic [15:0] ad;
assign y = {<<(ad'(B + 16'(O >>> 2)) - 16'hed){a[8:0]}}; assign e = {a[2:0],a[5:3],a[8:6]} << 7;
endmodule
