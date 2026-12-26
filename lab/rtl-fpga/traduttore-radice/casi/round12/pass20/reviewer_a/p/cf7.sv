
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] y; wire [7:0] ab = a + b; always_ff @(posedge clk) y <= $past(ab, 3); logic [7:0] z, p, r, s1; always_ff @(posedge clk) begin p <= ab; r <= p; s1 <= r; z <= s1; end assign o = y; assign e = z;
endmodule
