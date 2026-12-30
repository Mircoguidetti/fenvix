// systolic array with two weight banks, saturating accumulators, wide packed
module a1 #(parameter N=4, W=8, A=20)(input clk, rst_n, input bank, load, en, input [1:0] lrow, input signed [N-1:0][W-1:0] wd, din, output logic signed [N-1:0][A-1:0] acc, output logic [N-1:0] ovf);
 logic signed [1:0][N-1:0][N-1:0][W-1:0] w; logic signed [N-1:0][N-1:0][W-1:0] x; logic signed [N-1:0][N-1:0][A-1:0] s, sn; logic [N-1:0] on;
 function automatic logic signed [A-1:0] mac(input logic signed [A-1:0] p, input logic signed [W-1:0] a, b, output logic o);
  logic signed [A:0] t; t = p + a*b; o = t[A]!=t[A-1]; return o ? (t[A] ? {1'b1,{(A-1){1'b0}}} : {1'b0,{(A-1){1'b1}}}) : t[A-1:0]; endfunction
 always_ff @(posedge clk) if (load) for (int j=0;j<N;j++) w[~bank][lrow][j] <= wd[j];
 always_comb begin sn = s; on='0;
  for (int i=0;i<N;i++) for (int j=0;j<N;j++) begin logic o;
    if (!en) continue;
    sn[i][j] = mac(i==0 ? A'(0) : $signed(s[i-1][j]), x[i][j], w[bank][i][j], o); on[j] |= o; end end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin s<='0; x<='0; ovf<='0; end else begin s<=sn; ovf<=on;
  for (int i=0;i<N;i++) for (int j=0;j<N;j++) x[i][j] <= j==0 ? din[i] : x[i][j-1]; end
 assign acc = s[N-1];
endmodule
