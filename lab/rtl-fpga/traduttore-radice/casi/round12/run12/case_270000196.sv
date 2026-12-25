//C clk=2
module case_270000196(input clk, v, input [7:0] a,b,c, input [31:0] q, input [99:0] wa, output logic [64:0] o0, output logic [134:0] o1, output logic [126:0] o2);
function automatic logic [96:0] f0(input logic v); logic [96:0] t; case (a[1:0]) 0: begin t[71 +: 26] = {26{(q[7:0]>b)}}; t[0 +: 9] = 9'(-9'(b[3])); t[9 +: 62] = 62'(40'({q,a,b,c})); end 1: t = ((&c) ? {(44'(q)+44'(b)),6'(-6'(c[a[2:0]])),3'h5,44'hc180902a6ad} : {(58'(a)-58'(q)),(~30'((a<b))),{9{a[0]}}}); default: t = '1; endcase return t+1; endfunction
function automatic logic [99:0] f1(input logic v); logic [99:0] t; t = '0; for (int k=0;k<12;k++) t[k*8 +: 8] = 8'(a); return t>>1; endfunction
always_ff @(posedge clk) if (c[a[2:0]]) o0 <= {7'(f0((^q))),44'h61f892264b0,14'({q,a,b,c})}; else o0 <= o0>>32;
always_comb begin logic [134:0] t; t[0 +: 27] = (~27'((a==c))); t[27 +: 108] = 108'(40'(a)); o1 = 135'(t>wa); end
always_ff @(posedge clk) begin logic [126:0] t; if ((a<b)) begin t[0 +: 10] = 10'(a); t[114 +: 13] = 13'(f0((a<b))); t[10 +: 104] = 104'(40'(a)); end else t = {60'(40'(f0((a==c)))),66'(40'hfbe853eb0b),1'(a)}; o2 <= 127'(t==wa); end
endmodule
