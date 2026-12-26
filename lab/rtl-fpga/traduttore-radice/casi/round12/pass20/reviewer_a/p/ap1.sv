
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic y; initial y = 0; assert property (@(posedge clk) c |-> a[0]) else y <= 1; assign o = y; logic z = 0; always_ff @(posedge clk) if (c && !a[0]) z <= 1; assign e = z;
endmodule
