
module t9(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
function int f(input [7:0] z); int k; k = 0; for (int j = 0; j < 8; j++) k += z[j]; return k; endfunction assign y = f(a[7:0]); assign e = $countones(a[7:0]);
endmodule
