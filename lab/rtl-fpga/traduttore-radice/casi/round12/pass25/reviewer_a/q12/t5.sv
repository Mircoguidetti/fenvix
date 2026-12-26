
module t5(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
always_comb begin $swrite(y, "%s", "AB"); end assign e = 16'h4142;
endmodule
