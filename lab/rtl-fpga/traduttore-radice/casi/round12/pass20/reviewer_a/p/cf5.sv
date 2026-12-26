
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] y; always_ff @(posedge clk) if (c) y <= y + $past(y); logic [7:0] p; logic [7:0] z; always_ff @(posedge clk) begin p <= z; if (c) z <= z + p; end assign o = y; assign e = z;
endmodule
