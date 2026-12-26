module sfn #(parameter int N=4, parameter int W=7)(input clk, input signed [N-1:0][W-1:0] x, input signed [W-1:0] k[N], output logic signed [2*W+$clog2(N)-1:0] y, output logic signed [W-1:0] mx, output logic [W-1:0] sat, output logic [N*W-1:0] rev);
 logic signed [2*W+$clog2(N)-1:0] s; logic signed [W-1:0] m;
 always_comb begin s='0; m={1'b1,{(W-1){1'b0}}}; for(int i=0;i<N;i++) begin s += $signed(x[i])*k[i]; if($signed(x[i])>m) m=$signed(x[i]); end end
 always_comb if(s > (2**(W-1))-1) sat={1'b0,{(W-1){1'b1}}}; else if(s < -(2**(W-1))) sat={1'b1,{(W-1){1'b0}}}; else sat=s[W-1:0];
 always_ff @(posedge clk) begin y<=s>>>1; mx<=m; end
 always_comb rev = {<<W{x}};
endmodule
