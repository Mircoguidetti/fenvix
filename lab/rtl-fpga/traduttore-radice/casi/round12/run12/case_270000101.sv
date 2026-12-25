//C clk=2
module case_270000101(input clk, v, input [7:0] a,b,c, input [31:0] q, input [99:0] wa, output logic [126:0] o0, output logic [64:0] o1, output logic [94:0] o2);
function automatic logic [94:0] f0(input logic v); logic [94:0] t; t = '0; for (int k=0;k<5;k++) t[k*16 +: 16] = 16'(a); return ~t; endfunction
function automatic logic [64:0] f1(input logic v); logic [64:0] t; t = '0; t[a[5:0] +: 1] = (1'(q)+1'(b)); return t>>1; endfunction
always_ff @(posedge clk) if ((q[7:0]>b)) o0 <= {19'(-19'(c[a[2:0]])),108'(40'(f0(a[0])))}; else o0 <= o0>>32;
logic [64:0] n1; always_comb begin n1 = (wa+1); n1[b[4:0] +: 1] = 1'(f0(b[3])); end assign o1 = n1;
always_ff @(posedge clk) begin if (b[3]) o2[0 +: 23] <= 23'(f0(v)); if ((^q))  o2[23 +: 72] <= 72'(40'(-40'(c[a[2:0]]))); if (c[7]) o2 <= o2<<2; end
endmodule
