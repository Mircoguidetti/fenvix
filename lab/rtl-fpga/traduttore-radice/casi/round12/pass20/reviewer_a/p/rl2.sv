
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam real G = 0.75; assign o = int'(a * G); assign e = 0;
endmodule
