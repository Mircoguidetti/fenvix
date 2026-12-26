`define BODY logic [3:0][7:0] v; assign v = '{default: 4'd3}; assign o = v; assign e = 32'h03030303;
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
`BODY
endmodule
