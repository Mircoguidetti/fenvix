// packed struct through ports with part drive, functional coverage of -: and variable field, signed compare chain, mixed negedge regfile
package q; typedef struct packed {logic signed [11:0] re, im;} cpx; function automatic cpx cm(cpx a,b); logic signed [23:0] t; t=a.re*b.re-a.im*b.im; cm.re=t[22-:12]; t=a.re*b.im+a.im*b.re; cm.im=t[22-:12]; endfunction endpackage
module bf import q::*; (input clk, input cpx a,b,w, output cpx x,y); cpx m; assign m=cm(b,w); always_ff @(posedge clk) begin x.re<=(a.re+m.re)>>>1; x.im<=(a.im+m.im)>>>1; y.re<=(a.re-m.re)>>>1; y.im<=(a.im-m.im)>>>1; end endmodule
module n3 import q::*; #(parameter LG=3)(input clk, input [2**LG-1:0][23:0] i, output [2**LG-1:0][23:0] o);
 localparam N=2**LG; cpx s [LG+1][N]; function automatic cpx tw(int k); case (k) 0: tw='{12'sd2047,12'sd0}; 1: tw='{12'sd1447,-12'sd1448}; 2: tw='{12'sd0,-12'sd2048}; default: tw='{-12'sd1448,-12'sd1448}; endcase endfunction
 function automatic int rv(int x); rv=0; for (int b=0;b<LG;b++) rv|=((x>>b)&1)<<(LG-1-b); endfunction
 for (genvar k=0;k<N;k++) begin assign s[0][k]=i[rv(k)]; assign o[k]=s[LG][k]; end
 for (genvar l=0;l<LG;l++) for (genvar g=0;g<N;g+=2<<l) for (genvar j=0;j<(1<<l);j++) bf u(clk,s[l][g+j],s[l][g+j+(1<<l)],tw(j<<(LG-1-l)),s[l+1][g+j],s[l+1][g+j+(1<<l)]);
endmodule
