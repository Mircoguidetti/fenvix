
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
sequence s1; @(posedge clk) a[0] ##1 b[0]; endsequence logic y = 0; assert property (s1) else y <= 1; assign o = y; logic z = 0, p = 0; always_ff @(posedge clk) begin p <= a[0]; if (!a[0] || p && !b[0]) z <= 1; end assign e = z;
endmodule
