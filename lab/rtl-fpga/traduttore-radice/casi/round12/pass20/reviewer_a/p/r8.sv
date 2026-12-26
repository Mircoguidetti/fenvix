
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic signed [3:0] x; always_ff @(posedge clk) x <= s; assign o = x; logic [31:0] z; always_ff @(posedge clk) z <= {{28{s[3]}}, s[3:0]}; assign e = z;
endmodule
