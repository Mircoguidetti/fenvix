
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] y; initial y = 0; assert property (@(posedge clk) disable iff (b[0]) c |=> a[0]) else y <= y + 1; assign o = y; logic [7:0] z = 0; logic p = 0; always_ff @(posedge clk) begin p <= c & !b[0]; if (p && !b[0] && !a[0]) z <= z + 1; end assign e = z;
endmodule
