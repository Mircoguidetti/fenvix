
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; always_ff @(posedge clk) begin static int n = 5; n = n + 1; x <= n; end logic [7:0] z = 5; logic [7:0] y; always_ff @(posedge clk) begin z <= z + 1; y <= z + 1; end assign o = x; assign e = y;
endmodule
