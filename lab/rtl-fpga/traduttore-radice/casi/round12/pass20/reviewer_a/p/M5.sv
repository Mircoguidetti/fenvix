`define BODY assign o = (s ** 2) + a; assign e = 32'(s) ** 2;
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
`BODY
endmodule
