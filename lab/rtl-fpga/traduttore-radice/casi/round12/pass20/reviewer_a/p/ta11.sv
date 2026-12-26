
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam logic [3:0][7:0] T = '{1, 2, 3, 4}; assign o = T[a[1:0]]; assign e = 4 - a[1:0];
endmodule
