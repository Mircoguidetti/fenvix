
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [31:0] p = 64'($signed(w)) >>> 40; assign o = p; assign e = {{24{w[31]}}, w[31:24]} >>> 0;
endmodule
