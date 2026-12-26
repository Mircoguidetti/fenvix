
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] y; always_ff @(posedge clk) begin : p logic [7:0] n; n = a; for (int i = 0; i < 3; i++) begin : q logic [7:0] n; n = i; y <= n; end o <= n; end logic [7:0] z; always_ff @(posedge clk) z <= a; assign e = z;
endmodule
