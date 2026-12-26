
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; always_ff @(posedge clk) if (a[0]) x <= b; else if (a[1]) x <= x + 1; else x <= x << 1; logic [7:0] z; always_ff @(posedge clk) z <= a[0] ? b : a[1] ? z + 8'd1 : {z[6:0], 1'b0}; assign o = x; assign e = z;
endmodule
