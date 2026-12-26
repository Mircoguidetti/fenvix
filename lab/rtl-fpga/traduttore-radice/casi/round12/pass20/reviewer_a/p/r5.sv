
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [31:0] x, y; always_ff @(posedge clk) {x[7:0], y[7:0]} <= {a, b} + 16'd1; always_ff @(posedge clk) {x[31:8], y[31:8]} <= 0; assign o = {x[7:0], y[7:0]}; logic [15:0] z; always_ff @(posedge clk) z <= {a, b} + 16'd1; assign e = z;
endmodule
