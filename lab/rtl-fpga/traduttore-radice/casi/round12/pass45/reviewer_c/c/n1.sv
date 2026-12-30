// top n1a
// top n1b
// top n1c
// top n1d
// top n1e
module n1a(input logic clk,rst_n,h, input logic [3:0] w, output logic [14:0] t); function automatic logic [14:0] up(input logic [14:0] o, input logic [3:0] w); int n; up=o; n=0; for (int l=3;l>=0;l--) begin up[n]=~w[l]; n=2*n+1+int'(w[l]); end endfunction
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) t<='0; else if (h) t<=up(t,w); endmodule
module n1b(input logic clk,rst_n,h, input logic [3:0] w, output logic [14:0] t); always_ff @(posedge clk or negedge rst_n) if (!rst_n) t<='0; else if (h) begin int n; n=0; for (int l=3;l>=0;l--) begin t[n]<=~w[l]; n=2*n+1+int'(w[l]); end end endmodule
module n1c(input logic clk, input logic [7:0][15:0] x, output logic [15:0] y); function automatic logic [15:0] mxf(input logic [7:0][15:0] x); logic [7:0][15:0] s [2]; s[0]=x; s[1]='0; for (int l=4;l>0;l/=2) begin for (int i=0;i<l;i++) s[1][i]=s[0][2*i]>s[0][2*i+1]?s[0][2*i]:s[0][2*i+1]; s[0]=s[1]; end return s[0][0]; endfunction always_ff @(posedge clk) y<=mxf(x); endmodule
module n1d(input logic clk, input logic [7:0][15:0] x, output logic [15:0] y); function automatic logic [15:0] mxf(input logic [7:0][15:0] x); logic [7:0][15:0] s; s=x; for (int l=4;l>0;l/=2) for (int i=0;i<l;i++) s[i]=s[2*i]>s[2*i+1]?s[2*i]:s[2*i+1]; return s[0]; endfunction always_ff @(posedge clk) y<=mxf(x); endmodule
module n1e(input logic clk, input logic [7:0][15:0] x, output logic [15:0] y); logic [7:0][15:0] s; always_comb begin s=x; for (int l=4;l>0;l/=2) for (int i=0;i<l;i++) s[i]=s[2*i]>s[2*i+1]?s[2*i]:s[2*i+1]; end always_ff @(posedge clk) y<=s[0]; endmodule
