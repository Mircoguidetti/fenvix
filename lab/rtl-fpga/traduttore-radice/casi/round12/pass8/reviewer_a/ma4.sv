module ma4(input clk, input [15:0] p, q, input [2:0] s, output logic [63:0] y, output logic [47:0] w);
 int a; assign a = p > q; assign y = {32'(p) * 32'(q), a}; assign w = 48'(32'(p < q)) + 48'(p);
endmodule
