module a5 #(parameter N=4)(input clk, input signed [N-1:0][7:0] a, w, output logic signed [31:0] y);
 // adder tree in one array of levels
 localparam L=$clog2(N); logic signed [31:0] t [0:L][0:N-1];
 always_comb begin for (int i=0;i<N;i++) t[0][i] = $signed(a[i])*$signed(w[i]);
  for (int l=1;l<=L;l++) for (int i=0;i<N;i++) t[l][i] = i < (N>>l) ? t[l-1][2*i]+t[l-1][2*i+1] : '0; end
 always_ff @(posedge clk) y<=t[L][0];
endmodule
