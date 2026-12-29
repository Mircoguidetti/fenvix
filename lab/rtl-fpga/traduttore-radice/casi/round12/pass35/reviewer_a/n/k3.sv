`define T(x) x[s+r]
module t(input [15:0] v, input [2:0] s, r, output y); wire [8:1] d=v[15:8]; wire [7:0] e=v[7:0]; assign y=`T(e) ^ `T(d); endmodule
