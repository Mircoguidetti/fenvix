//# p8
module t(input clk, input [7:0] a, output [31:0] o, output [31:0] p, q); localparam logic [63:0] B = 64'h1_0000_0001; assign o = $clog2(B), p = $clog2(a), q = {$countones(a), $onehot(a), $onehot0(a), $bits(a), 8'($clog2(33'h1_0000_0000))}; endmodule
