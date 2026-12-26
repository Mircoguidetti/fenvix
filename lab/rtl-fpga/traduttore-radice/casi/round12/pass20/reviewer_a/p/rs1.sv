
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; always_ff @(posedge clk) begin x <= x + 1; if (c) x <= '0; end logic [7:0] y; always_ff @(posedge clk) y <= c ? 0 : y + 1; assign o = x; assign e = y;
endmodule
