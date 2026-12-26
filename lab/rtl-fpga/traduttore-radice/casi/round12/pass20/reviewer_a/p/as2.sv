
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic y; always_ff @(posedge clk) assert (a < b) y <= 1; else y <= 0; logic z; always_ff @(posedge clk) z <= a < b; assign o = y; assign e = z;
endmodule
