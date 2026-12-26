
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire y1, y2, y3, y4; nand (y1, a[0], a[1], a[2]); xnor (y2, a[0], a[1], a[2]); nor (y3, a[0], a[1], a[2]); not (y4, a[3]); assign o = {y4, y3, y2, y1}; assign e = {~a[3], ~|a[2:0], ~^a[2:0], ~&a[2:0]};
endmodule
