
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x [3]; always_ff @(posedge clk) x <= '{a, x[0], x[1]}; assign o = {x[2], x[1], x[0]}; logic [23:0] z; always_ff @(posedge clk) z <= {z[15:0], a}; assign e = z;
endmodule
