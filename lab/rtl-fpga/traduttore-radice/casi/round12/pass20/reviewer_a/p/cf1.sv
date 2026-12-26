
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic y; always_ff @(posedge clk) y <= $isunknown(a) + $onehot0(b) ; logic z; always_ff @(posedge clk) z <= (b & (b - 8'd1)) == 0; assign o = y; assign e = z;
endmodule
