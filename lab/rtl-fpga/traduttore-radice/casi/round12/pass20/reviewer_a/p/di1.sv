
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = a / 3 % 5; assign e = (a / 8'd3) % 8'd5;
endmodule
