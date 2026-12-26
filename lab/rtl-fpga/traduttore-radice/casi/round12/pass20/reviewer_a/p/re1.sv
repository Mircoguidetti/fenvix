
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam int P = $rtoi(7.9); localparam int Q = 7.5; localparam int R = int'(-2.5); assign o = P + Q * 16 + R * 256; assign e = 7 + 8 * 16 - 3 * 256;
endmodule
