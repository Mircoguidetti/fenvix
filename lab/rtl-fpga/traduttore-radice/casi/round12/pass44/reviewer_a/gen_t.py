import sys
n=int(sys.argv[2]); k=sys.argv[1]; L=max(1,(n-1).bit_length())
T={
"benes":f"""module benes(input clk, input [{L-1}:0][{n-1}:0] ctl, input [{n-1}:0][15:0] d, output logic [{n-1}:0][15:0] q);
 logic [{L}:0][{n-1}:0][15:0] x; always_comb begin x='0; x[0]=d; for (int s=0;s<{L};s++) for (int i=0;i<{n};i++) x[s+1][i] = ctl[s][i] ? x[s][i^(1<<s)] : x[s][i]; end always_ff @(posedge clk) q<=x[{L}]; endmodule""",
"benesin":f"""module benesin(input clk, input [{L-1}:0][{n-1}:0] ctl, input [{n-1}:0][15:0] d, output logic [{n-1}:0][15:0] q);
 logic [{n-1}:0][15:0] x; logic [15:0] t; always_comb begin x=d; t='0; for (int s=0;s<{L};s++) for (int i=0;i<{n};i++) if (i < (i^(1<<s)) && ctl[s][i]) begin t=x[i]; x[i]=x[i^(1<<s)]; x[i^(1<<s)]=t; end end always_ff @(posedge clk) q<=x; endmodule""",
"stencil":f"""module stencil(input clk, ld, en, input [{L-1}:0] r, input [{n-1}:0][15:0] d, output logic [{n-1}:0][15:0] q);
 logic [{n-1}:0][{n-1}:0][15:0] g, h; always_comb begin h=g; for (int i=0;i<{n};i++) for (int j=0;j<{n};j++) begin automatic logic [17:0] s; s = g[(i+{n-1})%{n}][j]+g[(i+1)%{n}][j]+g[i][(j+{n-1})%{n}]+g[i][(j+1)%{n}]; if (en && g[i][j]!=s[17:2]) h[i][j]=s[17:2]; end if (ld) h[r]=d; q=g[r]; end always_ff @(posedge clk) g<=h; endmodule""",
"macc":f"""module macc(input clk, rst, input signed [{n-1}:0][7:0] x, input signed [{n-1}:0][{n-1}:0][7:0] w, output logic signed [{n-1}:0][31:0] y);
 logic signed [{n-1}:0][31:0] a; always_comb begin a='0; for (int i=0;i<{n};i++) for (int j=0;j<{n};j++) a[i] = $signed(a[i]) + $signed(w[i][j])*$signed(x[j]); for (int i=0;i<{n};i++) if (a[i][31]) a[i]='0; else if (a[i][30:0]>31'd65535) a[i]=32'd65535; end always_ff @(posedge clk) if (rst) y<='0; else y<=a; endmodule""",
"skew":f"""module skew(input clk, en, input [{n-1}:0][15:0] d, output logic [{n-1}:0][15:0] q);
 logic [{n-1}:0][{n-1}:0][15:0] s; always_ff @(posedge clk) if (en) for (int i=0;i<{n};i++) for (int j=0;j<=i;j++) s[i][j] <= j==0 ? d[i] : s[i][j-1]; always_comb for (int i=0;i<{n};i++) q[i]=s[i][i]; endmodule""",
"lzpack":f"""module lzpack(input clk, input [{n-1}:0][15:0] d, output logic [{n*16-1}:0] q, output logic [{L+4}:0] len);
 logic [{n*16-1}:0] b; logic [{L+4}:0] p; always_comb begin b='0; p='0; for (int i=0;i<{n};i++) begin if (d[i][15:8]==0) begin b[p +: 8] = d[i][7:0]; p = p + 8; end else begin b[p +: 16] = d[i]; p = p+16; end end end always_ff @(posedge clk) begin q<=b; len<=p; end endmodule""",
"wq":f"""typedef struct packed {{logic v; logic [3:0] op; logic [{n*8-1}:0] d; logic [{n-1}:0] m;}} wq_t;
module wq(input clk, rst_n, input push, pop, input wq_t i, input [2:0] ha, input [{n-1}:0] hm, input [{n*8-1}:0] hd, output wq_t o, output logic f);
 wq_t [7:0] q; logic [3:0] w, r; assign o=q[r[2:0]]; assign f=(w-r)==8; always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin q<='0; w<=0; r<=0; end else begin if (push&&!f) begin q[w[2:0]]<=i; w<=w+1; end if (pop&&w!=r) begin q[r[2:0]].v<=0; r<=r+1; end
  for (int b=0;b<{n};b++) if (hm[b]) begin q[ha].d[b*8+:8]<=hd[b*8+:8]; q[ha].m[b]<=1; end end endmodule""",
"tri":f"""module tri_(input clk, en, input [{L-1}:0] k, input [{n-1}:0][{n-1}:0][15:0] a, input ld, output logic [{n-1}:0][{n-1}:0][15:0] m);
 always_ff @(posedge clk) if (ld) m<=a; else if (en) for (int i=0;i<{n};i++) for (int j=0;j<{n};j++) if (i>k && j>=k) m[i][j] <= m[i][j] - 16'(m[i][k]*m[k][j]); endmodule""",
}
print(T[k])
