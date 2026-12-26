
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] y; always_ff @(posedge clk) begin unique if (a[0]) y <= 1; else if (!a[0]) y <= 2; end logic [7:0] z; always_ff @(posedge clk) z <= a[0] ? 1 : 2; assign o = y; assign e = z;
endmodule
