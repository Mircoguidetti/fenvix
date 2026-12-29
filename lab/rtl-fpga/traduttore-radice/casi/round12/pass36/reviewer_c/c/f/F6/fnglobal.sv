package p; localparam int N = 4; function automatic logic [N-1:0][7:0] shl(input logic [N-1:0][7:0] x, input int s); for (int i=0;i<N;i++) shl[i] = i >= s ? x[i-s] : '0; endfunction endpackage
module t(input logic [3:0][7:0] x, input logic [1:0] s, output logic [3:0][7:0] y, z); assign y = p::shl(x, s); assign z = p::shl(x, 32'd1); endmodule
