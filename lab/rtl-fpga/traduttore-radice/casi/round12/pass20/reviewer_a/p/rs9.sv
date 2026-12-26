
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x [2]; always_ff @(posedge clk) x <= c ? '{a, b} : '{x[1], x[0]}; assign o = {x[0], x[1]}; logic [15:0] z; always_ff @(posedge clk) z <= c ? {a, b} : {z[7:0], z[15:8]}; assign e = z;
endmodule
