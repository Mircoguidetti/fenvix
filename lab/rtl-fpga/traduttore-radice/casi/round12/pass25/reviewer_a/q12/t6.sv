
module t6(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
typedef enum logic [1:0] {A=1,B=2} b; b v; int ok; always_comb begin v = A; ok = $cast(v, i); y = {ok[0], v}; end assign e = i==1||i==2 ? {1'b1, i[1:0]} : 1;
endmodule
