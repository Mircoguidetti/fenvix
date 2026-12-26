
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
default clocking cb @(posedge clk); endclocking logic y; always_ff @(posedge clk) y <= $stable(a); logic [7:0] p; logic z; always_ff @(posedge clk) begin p <= a; z <= p == a; end assign o = y; assign e = z;
endmodule
