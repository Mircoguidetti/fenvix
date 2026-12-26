`define BODY logic [1:0] x, y; assign x = a; assign y = b; always_comb begin o = 0; repeat (x + y) o++; end wire [1:0] z = x + y; assign e = z;
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
`BODY
endmodule
