// posit/fp add with variable shifts, sticky mask functions, unsigned/signed mix ternary
module f2 #(parameter E=8,M=23)(input logic clk, v, input logic [E+M:0] a, b, output logic [E+M:0] r, output logic rv, output logic [2:0] fl);
 function automatic logic [M+3:0] rs(input logic [M+3:0] x, input logic [E-1:0] n); logic [M+3:0] m; m = (n >= M+4) ? '1 : ((M+4)'(1) << n) - 1'b1; return n >= M+4 ? (M+4)'(|x) : (x >> n) | (M+4)'(|(x & m)); endfunction
 logic s1; logic [E-1:0] e1; logic [M+3:0] ma, mb; logic sub, v1; logic [E+M:0] hi, lo; logic [M+4:0] sm; logic [E:0] e2; logic [M+3:0] nm; int lz;
 always_comb {hi,lo} = a[E+M-1:0] >= b[E+M-1:0] ? {a,b} : {b,a};
 always_ff @(posedge clk) begin v1<=v; if (v) begin s1<=hi[E+M]; e1<=hi[M+:E]; sub<=hi[E+M]^lo[E+M]; ma<={|hi[M+:E],hi[M-1:0],3'b0}; mb<=rs({|lo[M+:E],lo[M-1:0],3'b0}, hi[M+:E]-lo[M+:E]); end end
 always_comb begin sm = sub ? ma - mb : ma + mb; lz = M+4; for (int i=0;i<=M+3;i++) if (sm[i]) lz = M+3-i; 
  if (sm[M+4]) begin nm = {sm[M+4:2], sm[1]|sm[0]}; e2 = e1 + 1; end else if (lz < e1) begin nm = sm[M+3:0] << lz; e2 = e1 - lz; end else begin nm = sm[M+3:0] << (e1 ? e1 - 1 : 0); e2 = 0; end end
 wire up = nm[2] & (nm[1] | nm[0] | nm[3]); wire [E+M:0] pk = {e2[E:0], nm[M+2:3]} + up;
 always_ff @(posedge clk) begin rv<=v1; r <= {s1 & |sm, pk[E+M-1:0]}; fl <= {&pk[M+:E], sm=='0, |nm[2:0]}; end endmodule
