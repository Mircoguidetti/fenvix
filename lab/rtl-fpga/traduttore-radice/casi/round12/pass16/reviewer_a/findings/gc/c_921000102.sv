module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module t(input clk, input [7:0] a, input signed [31:0] b, input [69:0] c, output logic [39:0] o0, output logic [39:0] o1, output logic [39:0] o2);
 wire [15:0] k0; assign k0 = {9'h1ee, 7'h0};
 wire signed [31:0] k1; assign k1 = {13'h1, 19'h1};
 logic signed [69:0] k2; always_comb begin k2 = 70'h1fffffffffffffffff; k2 = k2 ^ 70'h36394078b882491330; end
 logic [31:0] mk3 [2]; assign mk3[0] = 32'h80000000; assign mk3[1] = 32'hffffffff; wire [31:0] k3 = mk3[1];
 logic signed [31:0] mk4 [2]; assign mk4[0] = 32'h80000000; assign mk4[1] = 32'h7fffffff; wire signed [31:0] k4 = mk4[1];
 wire signed [63:0] k5; assign k5 = 64'h18fb9cb76e696425;
 logic [32:0] w0; always_comb w0 = k2[20];
 wire signed [0:0] w1 = $signed(4'(b));
 logic [2:0] w2; always_comb w2 = ((k5 ? k3 : k2) >> (k2 ^ k5));
 logic signed [15:0] w3; always_comb w3 = ((w0 < b) * (k0 * k3));
 assign o0 = !(|(w0));
 always_ff @(posedge clk) if ((k4 | 8'h7f)) o1 <= ((a ? b : w0) >>> (c / b)); else o1 <= (b | b);
 assign o2 = (!(k2) * (a | w2));
endmodule
