
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = a[0] ? s >>> 1 : 8'd3; assign e = a[0] ? {25'b0, s[7:1]} : 3;
endmodule
