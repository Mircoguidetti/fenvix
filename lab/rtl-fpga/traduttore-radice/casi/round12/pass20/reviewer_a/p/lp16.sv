
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam A = 8'shf0; localparam B = A >>> 2; localparam C = {A} >>> 2; assign o = {8'(B), 8'(C)}; assign e = 16'hfc3c;
endmodule
