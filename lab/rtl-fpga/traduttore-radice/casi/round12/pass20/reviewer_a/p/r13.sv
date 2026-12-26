
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
task automatic tk(input [7:0] x, output [7:0] y); y = x + 1; endtask always_comb begin logic [7:0] y; tk(a, y); o = y; end wire [7:0] z = a + 1; assign e = z;
endmodule
