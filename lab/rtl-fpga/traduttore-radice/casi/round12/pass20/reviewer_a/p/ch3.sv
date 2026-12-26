
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = s - 1 < a; assign e = {24'b0,s} - 32'd1 < {24'b0, a};
endmodule
