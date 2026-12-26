// foreach over vectors whose size is not a power of two, 2-D reads: false notes?
module u1 #(parameter N=5, M=3)(input clk, input [M-1:0][N-1:0] g, input [N-1:0][1:0] s, input [N-1:0][3:0] d, output logic [N-1:0] y, output logic [N-1:0] z, output logic [3:0] mx);
 always_comb begin foreach(y[i]) y[i]=g[0][i]; end always_comb begin mx='0; foreach(d[i]) if(d[i]>mx) mx=d[i]; end always_ff @(posedge clk) foreach(z[i]) z[i]<=d[i][s[i]]; endmodule
