
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x, y; always_ff @(posedge clk) begin x <= a; y <= x; end logic [15:0] z; always_ff @(posedge clk) z <= {z[7:0], a}; assign o = {x, y}; assign e = z;
endmodule
