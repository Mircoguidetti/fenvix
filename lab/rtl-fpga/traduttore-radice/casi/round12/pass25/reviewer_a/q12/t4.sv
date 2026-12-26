
module t4(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
string z; always_comb begin $sformat(z, "%0d", i); y = z.len(); end assign e = i > 9 ? 2 : 1;
endmodule
