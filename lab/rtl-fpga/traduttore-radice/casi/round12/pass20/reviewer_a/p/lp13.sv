
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam [3:0] A = 12; assign o = {(A - 4'd10){2'b01}}; assign e = 5;
endmodule
