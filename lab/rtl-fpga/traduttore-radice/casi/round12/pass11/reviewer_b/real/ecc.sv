// top=top clocks=clk=2
module enc #(parameter D=64, localparam P=8)(input [D-1:0] d, output logic [P-1:0] p);
 function automatic logic [D-1:0] mask(int k); int c; c=0; mask='0; for (int i=1;c<D;i++) if ((i&(i-1))!=0) begin if (i[k]) mask[c]=1; c++; end endfunction
 for (genvar k=0;k<P-1;k++) begin : g localparam logic [D-1:0] M=mask(k); assign p[k]=^(d&M); end assign p[P-1]=^{d,p[P-2:0]};
endmodule
module top(input clk, rst, input [63:0] d, input [71:0] flip, input we, input [3:0] a, output logic [63:0] q, output logic ce, ue);
 logic [71:0] m[0:15]; logic [7:0] p, p2; logic [71:0] r; enc e(d,p); always_ff @(posedge clk) if (we) m[a]<={p,d}^flip; else r<=m[a]; enc f(r[63:0],p2);
 wire [7:0] sy={^r, p2[6:0]^r[70:64]}; logic [63:0] fix; always_comb begin int c; c=0; fix='0; for (int i=1;c<64;i++) if (|(i&(i-1))) begin fix[c]= sy[6:0]==i[6:0]; c++; end end
 always_ff @(posedge clk) begin q <= rst ? '0 : r[63:0]^(sy[7]?fix:'0); ce<= !rst & sy[7]; ue<=!rst & !sy[7] & |sy[6:0]; end
endmodule
