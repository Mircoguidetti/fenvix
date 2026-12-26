
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic x; always_ff @(posedge clk) x <= $rose(a[0]); logic p, y; always_ff @(posedge clk) begin p <= a[0]; y <= a[0] & ~p; end assign o = x; assign e = y;
endmodule
