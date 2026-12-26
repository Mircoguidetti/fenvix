
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] y; always_ff @(posedge clk) fork y <= a; join assign o = y; logic [7:0] z; always_ff @(posedge clk) z <= a; assign e = z;
endmodule
