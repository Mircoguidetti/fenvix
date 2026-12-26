
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; always_ff @(posedge clk) x <= $past(a, 2); logic [7:0] p, r, y; always_ff @(posedge clk) begin p <= a; r <= p; y <= r; end assign o = x; assign e = y;
endmodule
