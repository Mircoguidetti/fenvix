
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; always_ff @(posedge clk) begin x <= a; x[3:0] <= x[7:4]; if (c) x[7] <= 1; end logic [7:0] z; always_ff @(posedge clk) z <= {c | a[7], a[6:4], z[7:4]}; assign o = x; assign e = z;
endmodule
