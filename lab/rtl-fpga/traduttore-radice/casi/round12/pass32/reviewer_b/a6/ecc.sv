module ecc(input clk, input [63:0] d, input [71:0] c, output logic [71:0] enc, output logic [63:0] dec, output logic s,db);
 function automatic logic [6:0] syn(input logic [70:0] x); syn='0; for(int i=0;i<71;i++) if(x[i]) syn^=7'(i+1); endfunction
 function automatic logic [70:0] spread(input logic [63:0] x); int k; k=0; spread='0; for(int i=0;i<71;i++) if(((i+1)&i)!=0) begin spread[i]=x[k]; k++; end endfunction
 logic [70:0] e, f; logic [6:0] sy; always_comb begin e=spread(d); sy=syn(e); for(int i=0;i<7;i++) e[(1<<i)-1]=sy[i]; end always_ff @(posedge clk) enc<={^e,e};
 logic [6:0] sc; always_comb begin int k; k=0; f=c[70:0]; sc=syn(f); s=^c; db=!s&&sc!=0; if(s&&sc!=0&&sc<=71) f[sc-1]=~f[sc-1]; dec='0; for(int i=0;i<71;i++) if(((i+1)&i)!=0) begin dec[k]=f[i]; k++; end end endmodule
