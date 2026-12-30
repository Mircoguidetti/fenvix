// top u1a
// top u1b
// top u1c
// top u1d
// top u1e
// top u1f
// top u1g
// the new places of the last diff: lanes of a row read and written in ways that the generator `lanes` does not have
module u1a(input logic clk, input logic [2:0] a, input logic [255:0] d, input logic [7:0] m, output logic [255:0] o); // row of 256 bits, one lane at a fixed row after a write at a changing one
 logic [7:0][31:0] r [4]; always_ff @(posedge clk) begin automatic logic [7:0][31:0] t [4] = r; t[a[1:0]]=d; for (int i=0;i<8;i++) begin if (m[i]) t[0][i]=t[1][7-i]; t[2][i][15:0]=t[0][i][31:16]+t[2][i][15:0]; if (t[2][i][3]) t[a[1:0]][i]=t[3][i]; end r<=t; end assign o=r[a[1:0]]^r[2]; endmodule
module u1b(input logic clk, input logic [1:0] a,b, input logic [7:0][19:0] d, input logic [7:0] m, output logic [7:0][19:0] o); // partial writes that go over two lanes, reads that straddle
 logic [159:0] r [4]; always_ff @(posedge clk) begin for (int i=0;i<7;i++) if (m[i]) begin r[a][i*20+10+:20]<=d[i]; r[1][i*20+:20]<=r[a][(i+1)*20-5+:20]; end if (m[7]) r[b]<=d; if (m[0]) r[3][159-:7]<=r[3][6:0]; end assign o=r[b]; endmodule
module u1c(input logic clk, input logic [1:0] a, input logic [7:0][19:0] d, input logic [7:0] m, output logic [7:0][19:0] o); // logic: default row then patched, case in between, struct in the lane
 typedef struct packed {logic v; logic [3:0] t; logic [14:0] p;} e; e [7:0] s [3]; always_comb begin for (int k=0;k<3;k++) s[k]=k==1?d:'0; for (int i=0;i<8;i++) begin case (a) 0: s[0][i]=s[1][i]; 1: s[0][i].p=s[1][i].p+15'(s[1][(i+1)%8].t); 2: begin s[1][i].v=~s[1][i].v; s[0][i]='{s[1][i].v,4'(i),s[1][i].p}; end default: if (m[i]) s[0][i]=s[2][i]; else s[0][i].t=4'hf; endcase s[2][7-i]=s[0][i]; end end always_ff @(posedge clk) o<=s[2]^s[0]; endmodule
module u1d(input logic clk, input logic [2:0][1:0] a, input logic [3:0][39:0] d, output logic [3:0][39:0] o); // two indexes on the array, the first changes
 logic [3:0][39:0] r [2][3]; always_ff @(posedge clk) begin for (int l=0;l<4;l++) begin r[a[0][0]][a[1]%3][l]<=d[l]; r[1][2][l]<=r[0][l%3][3-l]^r[a[2][0]][1][l]; end if (a[2]==3) r[0]<=r[1]; end assign o=r[a[1][1]][a[2]%3]; endmodule
module u1e(input logic clk, input logic [3:0][39:0] d, input logic [3:0] m, output logic [3:0][39:0] o); // function with rows as arguments and local copies, called on lanes
 typedef logic [3:0][39:0] rw; typedef rw mx [2]; function automatic rw mix(input mx x, input logic [3:0] m); mx t; t=x; for (int i=0;i<4;i++) begin if (m[i]) begin t[0][i]=t[1][3-i]; t[1][i][7:0]=t[0][(i+1)%4][39-:8]; end else t[1][i]+=t[0][i]; end return t[0]^t[1]; endfunction mx s; always_comb begin s[0]=d; s[1]=o; end always_ff @(posedge clk) o<=mix(s,m); endmodule
module u1f(input logic clk, input logic [3:0][39:0] d, input logic [3:0] m, input logic [1:0] a, output logic [3:0][39:0] o); // break and continue between writes of the lanes
 logic [3:0][39:0] t [2]; always_comb begin t[0]=d; t[1]=~d; for (int i=0;i<4;i++) begin t[1][i]=t[0][i]+40'(i); if (!m[i]) continue; t[0][i]=t[1][(i+3)%4]; if (t[0][i][0]) break; t[1][i][a*8+:8]=8'hff; if (a==i) t[a[0]]=t[~a[0]]; end end always_ff @(posedge clk) o<=t[0]-t[1]; endmodule
module u1g(input logic clk,rst_n, input logic [0:3][0:39] d, input logic [3:0] m, input logic [1:0] a, output logic [0:3][0:39] o); // ascending rows, partial ascending slices
 logic [0:3][0:39] t [3:1]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) t<='{default:'1}; else begin for (int i=0;i<4;i++) begin if (m[i]) t[3][i]<=d[i]; t[2][i][0:7]<=t[3][i][32:39]; t[2][i][8+:32]<=t[a==0?1:a][i][0+:32]; end t[1]<=t[2]; if (m==5) t[1][a][10:19]<='0; end assign o=t[1]^t[2]; endmodule
