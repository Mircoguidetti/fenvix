
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam type T = logic signed [3:0]; T y; assign y = a[3:0]; assign o = y; assign e = {{28{a[3]}}, a[3:0]};
endmodule
