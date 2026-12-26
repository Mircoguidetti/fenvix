
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire y1, y2; buf (y1, y2, a[0]); assign o = {y1, y2}; assign e = {a[0], a[0]};
endmodule
