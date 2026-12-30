// zero-value expand + rotate + byte strobes on 4096 bit line with banked row state
module s5 #(parameter N=256)(input clk, input [N-1:0] be, input [N-1:0][7:0] d, input [8:0] rot, input we, input [1:0] ln, output logic [N-1:0][7:0] q);
 logic [3:0][N-1:0][7:0] m; logic [N-1:0][7:0] r;
 always_comb for (int i=0;i<N;i++) r[i] = d[9'(i+rot)];
 always_ff @(posedge clk) begin if (we) for (int i=0;i<N;i++) if (be[i]) m[ln][i] <= r[i]; q <= m[ln]; end
endmodule
