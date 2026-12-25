module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module t(input clk, input [7:0] a, input signed [31:0] b, input [69:0] c, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2);
 wire [32:0] k0; assign k0 = {9'h1ff, 24'h7fffff};
 wire signed [2:0] k1; assign k1 = 3'h7;
 logic signed [69:0] mk2 [2]; assign mk2[0] = 70'h200000000000000000; assign mk2[1] = 70'h224eb222f35bd9aca0; wire signed [69:0] k2 = mk2[0];
 logic [63:0] mk3 [2]; assign mk3[0] = 64'h7fffffffffffffff; assign mk3[1] = 64'hffffffffffffffff; wire [63:0] k3 = mk3[0];
 wire [0:0] k4; assign k4 = { 1'h1};
 wire [32:0] w0 = ((b >>> k2) >>> $signed(a));
 wire [32:0] w1 = (-(c) * -(w0));
 always_ff @(posedge clk) o0 <= {(a ? k4 : 4'h5), 40'(k3)};
 assign o1 = (|(k3) + (c << k3));
 always_ff @(posedge clk) o2 <= $signed((w1 ? k0 : a));
endmodule
