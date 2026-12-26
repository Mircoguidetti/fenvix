
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [1:0] x = a[1:0]; assign o = w[{x, 1'b0} + 3'd1 +: 2]; wire [2:0] z = {x,1'b1}; assign e = w[z +: 2];
endmodule
