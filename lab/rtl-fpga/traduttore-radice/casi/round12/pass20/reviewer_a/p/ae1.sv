
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; always_comb begin if ((x = a + b) > 5) o = x; else o = 0; end wire [7:0] z = a + b; assign e = z > 5 ? z : 0;
endmodule
