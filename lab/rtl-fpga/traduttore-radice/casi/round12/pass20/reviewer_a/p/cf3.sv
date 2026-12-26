
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic y; always_ff @(posedge clk) y <= $changed(a) & $fell(b); logic [7:0] p, r; logic z; always_ff @(posedge clk) begin p <= a; r <= b; z <= p != a && r[0] && !b[0]; end assign o = y; assign e = z;
endmodule
