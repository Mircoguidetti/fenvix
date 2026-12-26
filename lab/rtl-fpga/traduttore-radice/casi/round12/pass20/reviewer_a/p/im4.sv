
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic y; always_ff @(posedge clk) begin y <= 0; $assertoff; assert (a[0]) else y <= 1; end assign o = y; assign e = y;
endmodule
