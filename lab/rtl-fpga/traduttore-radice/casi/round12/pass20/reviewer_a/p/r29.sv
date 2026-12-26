
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; always_ff @(posedge clk) x <= $past(a, 1, c); logic [7:0] p, y; always_ff @(posedge clk) begin if (c) p <= a; y <= p; end assign o = x; assign e = y;
endmodule
