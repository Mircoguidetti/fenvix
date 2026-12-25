// time: new caches, a queue written bit by bit in a clocked process, 2-D
module k01 #(parameter N=64)(input clk, input [N-1:0] a, input [N-1:0] we, input [5:0] s, output logic [N-1:0] q [N], output logic [N-1:0] y);
 always_ff @(posedge clk) for (int r=0;r<N;r++) for (int c=0;c<N;c++) if (we[r]) q[r][c] <= a[c] ^ (r == c);
 assign y = q[s];
endmodule
