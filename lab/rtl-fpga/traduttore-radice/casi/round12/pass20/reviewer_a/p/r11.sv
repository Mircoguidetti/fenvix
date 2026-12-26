
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x [3]; always_ff @(posedge clk) begin x[1:2] <= x[0:1]; x[0] <= a; end assign o = {x[2], x[1], x[0]}; logic [23:0] z; always_ff @(posedge clk) z <= {z[15:0], a}; assign e = z;
endmodule
