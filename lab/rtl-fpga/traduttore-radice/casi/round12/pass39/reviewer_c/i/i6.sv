// log-scale exponent align adder tree (block floating), recursion module, generate case, defparam-free, max w/ function recursion by module
module mxt #(parameter N=8,W=8)(input signed [N-1:0][W-1:0] x, output signed [W-1:0] m, output [$clog2(N)-1:0] ix);
 generate if (N==2) begin assign ix=$signed(x[1])>$signed(x[0]); assign m=ix?x[1]:x[0]; end else begin wire signed [W-1:0] a,b; wire [$clog2(N)-2:0] ia,ib; mxt #(N/2,W) l(x[N/2-1:0],a,ia), h(x[N-1:N/2],b,ib); assign ix=b>a?{1'b1,ib}:{1'b0,ia}; assign m=b>a?b:a; end endgenerate
endmodule
module i6 #(parameter N=8)(input clk, input [N-1:0][15:0] f, output logic signed [7:0] me, output logic [2:0] ix, output logic signed [15:0] s, output logic of);
 logic signed [N-1:0][7:0] e; logic signed [N-1:0][8:0] m; logic signed [7:0] mm; logic [2:0] i0; for (genvar i=0;i<N;i++) begin assign e[i]=f[i][14:7]; assign m[i]=f[i][15]?-9'({2'b1,f[i][6:0]}):9'({2'b1,f[i][6:0]}); end mxt #(N,8) t(e,mm,i0);
 logic signed [15:0] sm; always_comb begin sm=0; for (int i=0;i<N;i++) begin automatic logic [7:0] sh=mm-$signed(e[i]); sm+=($signed(m[i])<<<4)>>>(sh>15?15:sh); end end
 always_ff @(posedge clk) begin me<=mm; ix<=i0; s<=sm; of<=sm>1000||sm<-1000; end
endmodule
