
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [3:0] x; always_ff @(posedge clk) begin x <= x + 1; if (x == 9) x <= 0; end logic [3:0] z; always_ff @(posedge clk) z <= z == 9 ? 0 : z + 4'd1; assign o = x; assign e = z;
endmodule
