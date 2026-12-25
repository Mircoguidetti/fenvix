module d8(input clk, input rst, input [7:0] a, output logic [7:0] c1, c2, output logic [15:0] sh, output logic dq, input [1:0] sel, output logic [7:0] o);
 logic ck2, ck4; always_ff @(posedge clk) if (rst) ck2<=0; else ck2<=~ck2; always_ff @(posedge ck2 or posedge rst) if (rst) ck4<=0; else ck4<=~ck4; always_ff @(posedge ck2) c1<=c1+a; always_ff @(posedge ck4) c2<=c1; wire mc = sel[0] ? ck2 : clk; always_ff @(posedge mc) sh<={sh[7:0],c1};
 assign dq = c1[0] ^ a[0]; always_comb unique0 case (1'b1) sel[0]: o=a; sel[1]: o=~a; default: o='0; endcase endmodule
