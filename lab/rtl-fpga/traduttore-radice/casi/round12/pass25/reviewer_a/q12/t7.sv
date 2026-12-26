
module t7(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
typedef enum logic [1:0] {A=1,B=2} b; b v; always_comb begin v = A; if (!$cast(v, i)) v = B; y = v; end assign e = i==1 ? 1 : 2;
endmodule
