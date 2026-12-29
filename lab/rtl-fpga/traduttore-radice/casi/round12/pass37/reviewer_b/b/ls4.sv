// adder tree with generate, params, functions in package; popcount; booth multiplier
package q; function automatic int clog(int n); clog=0; while((1<<clog)<n) clog++; endfunction
 parameter int L[4]='{3,1,4,1}; typedef logic signed [15:0] v4[4]; endpackage
module tree #(N=8,W=8)(input signed [W-1:0] x[N], output signed [W+q::clog(N)-1:0] y);
 generate if(N==1) assign y=x[0]; else begin wire signed [W+q::clog(N/2)-1:0] a; wire signed [W+q::clog(N-N/2)-1:0] b; wire signed [W-1:0] xa[N/2]; wire signed [W-1:0] xb[N-N/2];
  for(genvar i=0;i<N/2;i++) assign xa[i]=x[i]; for(genvar i=N/2;i<N;i++) assign xb[i-N/2]=x[i];
  tree #(N/2,W) l(xa,a); tree #(N-N/2,W) r(xb,b); assign y=a+b; end endgenerate endmodule
module ls4(input clk,input [6:0][7:0] d,input signed [7:0] a,b,output logic signed [10:0] y,output logic signed [15:0] p,output logic [5:0] pc, output logic signed [15:0] k);
 wire signed [7:0] x[7]; for(genvar i=0;i<7;i++) assign x[i]=d[i]; wire signed [10:0] t; tree #(7,8) u(x,t);
 logic signed [15:0] acc; always_comb begin acc=0; for(int i=0;i<4;i++) begin logic [2:0] g; g={b[2*i+1],b[2*i],i?b[2*i-1]:1'b0}; case(g) 1,2: acc+=16'(a)<<<(2*i); 3: acc+=16'(a)<<<(2*i+1); 4: acc-=16'(a)<<<(2*i+1); 5,6: acc-=16'(a)<<<(2*i); default:; endcase end end
 always_ff @(posedge clk) begin y<=t; p<=acc; pc<=$countones(d); k<=0; for(int i=0;i<4;i++) k<= $signed(d[i])*q::L[i]; end
endmodule
