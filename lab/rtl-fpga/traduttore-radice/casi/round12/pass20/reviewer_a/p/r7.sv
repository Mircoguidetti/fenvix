
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; always_ff @(posedge clk) begin x = a; x = x + b; o <= x; end logic [7:0] z; always_ff @(posedge clk) z <= a + b; assign e = z;
endmodule
