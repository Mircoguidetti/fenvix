module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic signed [79:0] p,q,m,n; always_comb begin p={sa,w,a,w}; q={{40{sb[7]}},sb,w}; if (q==0) q=1; m=p/q; n=p%q; y={m[31:0],n[31:0]}; end
logic [79:0] ap,aq,k,l; always_comb begin ap=p[79]?-p:p; aq=q[79]?-q:q; k=ap/aq; l=ap%aq; if(p[79]^q[79]) k=-k; if (p[79]) l=-l; r={k[31:0],l[31:0]}; end

endmodule
