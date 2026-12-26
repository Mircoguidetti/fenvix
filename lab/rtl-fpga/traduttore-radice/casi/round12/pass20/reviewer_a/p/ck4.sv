
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; always @(negedge clk) x <= a; always @(posedge clk) o <= x; logic [7:0] y; always @(negedge clk) y <= a; logic [7:0] z; always @(posedge clk) z <= y; assign e = z;
endmodule
