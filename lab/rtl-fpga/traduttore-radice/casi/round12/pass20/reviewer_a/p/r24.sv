
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; always_ff @(posedge clk) begin : bl if (a[0]) disable bl; x <= b; end logic [7:0] z; always_ff @(posedge clk) if (!a[0]) z <= b; assign o = x; assign e = z;
endmodule
