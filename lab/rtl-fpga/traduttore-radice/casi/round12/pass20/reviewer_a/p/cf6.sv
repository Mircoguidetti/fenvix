
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] y, x; always_ff @(posedge clk) begin x = a; y <= $sampled(x) ; end logic [7:0] z, p; always_ff @(posedge clk) begin p <= a; z <= p; end assign o = y; assign e = z;
endmodule
