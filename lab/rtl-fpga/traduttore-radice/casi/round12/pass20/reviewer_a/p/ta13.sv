
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam bit [3:0] T [4] = '{0: 5, 2: 7, default: 9}; assign o = T[a[1:0]]; assign e = a[1:0] == 0 ? 5 : a[1:0] == 2 ? 7 : 9;
endmodule
