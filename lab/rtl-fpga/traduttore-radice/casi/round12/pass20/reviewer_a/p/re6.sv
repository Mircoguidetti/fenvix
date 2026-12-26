
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam int D = $pow(2, 5); localparam int L = $clog2(100); assign o = D + L; assign e = 39;
endmodule
