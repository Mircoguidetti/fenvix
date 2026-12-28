module t(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] w [2]; assign w[0] = a & ~a; assign w[1] = a; always @(w[0]) o = a; endmodule
