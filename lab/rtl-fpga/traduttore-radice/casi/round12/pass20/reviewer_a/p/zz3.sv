
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [2:0] p; logic [7:0] m [8]; always_ff @(posedge clk) begin p <= p + 1; m[p + 1] <= b; end assign o = p; logic [2:0] z; always_ff @(posedge clk) z <= z + 1; assign e = z;
endmodule
