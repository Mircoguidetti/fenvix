// non-zero based & ascending vectors, part selects ascending, unpacked [1:4]
module h2(input clk,input [0:15] d,input [4:1] s,input [2:0] k,output logic [0:15] q,output logic [11:4] y,output logic [7:0] z[1:4],output logic [3:0] w,output logic u);
 logic [0:3][0:7] m; logic [15:8] h;
 always_ff @(posedge clk) begin q[k*2+:2]<=d[s-1-:2]; z[k[1:0]+1]<=d[0:7]; m[k[1:0]]<=d[8:15]; h[8+k]<=d[k]; y<={m[k[2:1]][0:3],h[k+8 -:4]}; w<=m[0:1][k[0]][4:7]; u<=m[2][k]; end
endmodule
