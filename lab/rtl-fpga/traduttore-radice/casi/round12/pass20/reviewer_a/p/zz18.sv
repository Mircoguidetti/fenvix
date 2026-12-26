
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [3:0] bcd; always_ff @(posedge clk) bcd <= bcd >= 9 ? 0 : bcd + 1; logic [3:0] z; always_ff @(posedge clk) z <= (z + 1) % 10; assign o = bcd; assign e = z;
endmodule
