module d4(input clk, input [3:0] a, input [31:0] v, output logic [5:0] pc, output logic [4:0] lz, output logic [31:0] rv, sp, output logic [7:0] bcd [3], output logic [6:0] seg, output logic [31:0] gray, output logic p, output int sq);
 always_comb pc = $countones(v); always_comb begin lz=31; for (int i=0;i<32;i++) if (v[i]) lz=5'(31-i); end always_comb foreach (rv[i]) rv[i]=v[31-i];
 always_comb begin automatic logic [23:0] t='0; for (int i=9;i>=0;i--) begin for (int k=0;k<3;k++) if (t[4*k +: 4]>=5) t[4*k +: 4] += 3; t={t[22:0],v[i]}; end for (int k=0;k<3;k++) bcd[k] = 8'(t[4*k +: 4]); end
 always_comb begin case (a) 4'h0: seg=7'h3f; 4'h1: seg=7'h06; 4'h2,4'h3: seg=7'h5b; default: seg='x; endcase end assign gray = v ^ (v>>>1); assign p = ~^v;
 always_comb begin sp='0; for (int i=0,j=0;i<32;i++) if (v[i]) begin sp[j]=1'b1; j++; end end
 always_comb begin automatic int r=0, x=int'(v[30:0]), b=1<<30; while (b>x) b>>=2; while (b!=0) begin if (x>=r+b) begin x-=r+b; r=(r>>1)+b; end else r>>=1; b>>=2; end sq=r; end endmodule
