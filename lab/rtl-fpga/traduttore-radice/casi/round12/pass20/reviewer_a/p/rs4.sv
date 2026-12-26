
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] m [4][2]; always_ff @(posedge clk) m[a[1:0]][c] <= b; assign o = m[a[3:2]][0]; logic [7:0] n [8]; always_ff @(posedge clk) n[{a[1:0], c}] <= b; assign e = n[{a[3:2], 1'b0}];
endmodule
