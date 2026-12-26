
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam logic [7:0] T [0:3] = '{1, 2, 3, 4}; localparam logic [7:0] R [3:0] = '{1, 2, 3, 4}; assign o = {T[a[1:0]], R[a[1:0]]}; assign e = {8'(a[1:0] + 1), 8'(4 - a[1:0])};
endmodule
