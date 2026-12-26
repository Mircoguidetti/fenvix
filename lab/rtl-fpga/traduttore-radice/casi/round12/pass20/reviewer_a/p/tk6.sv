
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] m [4]; task automatic tt(input [7:0] x, output [7:0] y); y = x + 1; endtask always_comb begin m = '{default: 0}; for (int i = 0; i < 4; i++) tt(a + i, m[i]); end assign o = {m[3], m[2], m[1], m[0]}; assign e = {8'(a + 4), 8'(a + 3), 8'(a + 2), 8'(a + 1)};
endmodule
