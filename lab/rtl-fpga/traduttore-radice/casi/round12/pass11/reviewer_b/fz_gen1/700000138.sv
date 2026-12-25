package pk; typedef enum logic [1:0] {S0,S1,S2,S3} st_e; typedef struct packed { logic v; logic [5:0] a; logic [15:0] d; logic [4:0] c; } s_t;
 function automatic logic [32:0] f0(input logic [32:0] x, y); logic [32:0] r; r = '0; r = x + y; if (r[32]) r = -r; else r = r - 33'hfc983f15; return r; endfunction
 function automatic void upd(input s_t x, output s_t y); y = x; y.d = x.d + 1'b1; y.v = ~x.v | (x.c == '0); if (x.a[0]) y.a = x.a ^ '1; endfunction
endpackage
module sub #(parameter W=8, D=4, K=1)(input logic clk, rst_n, en, input logic [W-1:0] d, output logic [W-1:0] q, output logic [D-1:0] vld); logic [1:0] dv; always_ff @(posedge clk or negedge rst_n) if (!rst_n) dv<=0; else if (en) dv<=dv+1'b1; logic c2; assign c2=dv[1]; always_ff @(posedge c2 or negedge rst_n) if (!rst_n) q<='0; else q<=q+d+W'(K); always_ff @(posedge clk) vld<={vld[D-2:0],c2}; endmodule
module t import pk::*; (input logic clk, rst_n, input logic [16:0] i0, input logic [95:0] i1, input logic [39:0] i2, input s_t is_, input logic [3:0] ix, iy, output logic [32:0] oq, output s_t os, output logic [63:0] ox, output logic [7:0] oy);
 logic [30:0] r0;
 logic [39:0] r1;
 logic [95:0] r2;
 logic [3:0] r3;
 s_t sr, sn; st_e st, stn; logic [4:0] arr [3]; logic [7:0][31:0] pk2; logic [4:0] tb [2][3]; logic [32:0] sq; logic [3:0] sv; int cnt;
 always_comb begin sn = sr; stn = st; unique case (st) S0: if (1'(f0(33'(is_.d), 33'($signed(33'(sr[ix[3:0]])) >>> 3'(i0))))) stn = S1; S1: begin sn.d = {1'(f0(33'(pk2), 33'(sv[0+:4]))), (15'(arr[1]) * 15'(iy))}; stn = 1'(f0(33'(sr.c), 33'(r0))) ? S2 : S3; end S2: begin sn.a = sn.a + 6'(ix[0+:2]); if (sn.a[0]) stn = S0; else sn.v = 1'b1; end S3: begin upd(sr, sn); if (((1'(sr.c) & 1'(st)) * 1'(is_.d))) stn = st_e'(2'($signed(31'(sr.c)) > $signed((1'(r1[3+:12]) ? 31'(i1[7+:47]) : 31'(sv[1+:1]))))); end endcase end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; sr <= '{v:1'b0, d:16'h8000, default:'0}; end else begin st <= stn; sr <= sn; if (1'(17'($signed(17'(r1)) >>> 3'(r0[ix[3:0]])) >= 17'(&96'(is_[iy[3:0]])))) sr.c <= (1'(f0(33'(arr[1]), 33'(i1[ix[3:0]]))) ? 5'(iy[0+:3]) : 5'(^4'(pk2[iy[3:0]]))); end
 logic [30:0] r0_n; always_comb begin r0_n = r0; if (1'(f0(33'(f0(33'(pk2[0]), 33'(r0))), (33'(r2) + 33'(sr))))) r0_n = 31'(signed'(128'(70'(pk2[iy[2:0]]) >= 70'(st[1+:1])))); else for (int i=0;i<8;i++) if (iy == i) r0_n[i] = ~r0_n[i]; end always_ff @(posedge clk) r0 <= r0_n;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) r1 <= 40'h0; else case (2'($signed((1'(r0) ? 2'(is_.a) : 2'(sr))) >>> 3'(i1[29+:35]))) 2'd0: r1 <= ((1'(sr) ? 40'(pk2[0]) : 40'(is_.d)) | 40'(9'(r0) != 9'(is_.a))); 2'd1, 2'd2: r1 <= r1 + ((40'(sv) >> 2'(pk2[21+:228])) - 40'h0); default: ; endcase
 always_ff @(posedge clk) case (2'h2) 2'd0: r2 <= 96'(&{1'(sq), 2'(st)}); 2'd1, 2'd2: r2 <= r2 + ((96'(st) & 96'(iy)) & 96'h800000000000000000000000); default: ; endcase
 logic [3:0] r3_n; always_comb begin r3_n = r3; if (1'(f0(33'($signed(4'(arr[1])) > $signed(4'(sr.d))), 33'(64'(sq) >= 64'(sr.d))))) r3_n = (~4'(pk2) << 4'(pk2[0])); else for (int i=0;i<4;i++) if (iy == i) r3_n[i] = ~r3_n[i]; end always_ff @(posedge clk) r3 <= r3_n;
 for (genvar g=0;g<3;g++) begin : ga always_ff @(posedge clk) if (!rst_n) arr[g] <= 5'(g); else if (ix == g) arr[g] <= (5'(ix) ^ 5'(96'(tb[ix[0]][iy%3]) != 96'(is_[ix[3:0]]))); else if (iy[g%4]) arr[g] <= arr[(g+1)%3] + 5'(f0(33'(65'(pk2[ix[3:0]]) == 65'(sr.c)), 33'(32'(tb[ix[0]][iy%3]) == 32'(i2[11+:15])))); end
 for (genvar g=0;g<8;g++) begin : gp if (g%2==0) assign pk2[g] = (1'(i1[iy[3:0]]) ? 32'(st) : 32'(sr)); else assign pk2[g] = pk2[g-1] + 32'(g) + 32'(signed'(128'(sr[1+:24]))); end
 always_comb begin for (int i=0;i<2;i++) for (int j=0;j<3;j++) tb[i][j] = i==0 ? arr[j] : arr[2-j] ^ 5'(j); if (ix[3]) tb[iy[0]][ix%3] = (1'(i0) ? 5'(i0[1+:16]) : 5'(st)); end
 sub #(.W(33), .D(4), .K(3)) u(.clk, .rst_n, .en((1'(i0) >> ~3'(i1[iy[3:0]]))), .d((33'(is_.d) | (1'(sv) ? 33'(sr.d) : 33'(arr[1])))), .q(sq), .vld(sv));
 always_ff @(posedge clk) if (!rst_n) cnt <= 0; else cnt <= cnt + int'(3'(16'(f0(33'(r1), 33'(ix[1+:3]))) < 16'($signed(16'(sr.c)) >>> 3'(i2[6+:23])))) - 2; assign oq = sq; assign os = sn; assign ox = (64'(pk2[193+:22]) - 64'(i2)) + 64'(cnt); always_comb begin oy = 8'hff; foreach (oy[i]) begin if (ix[i%4] && 1'($signed((1'(pk2) ? 65'(i2) : 65'(arr[ix%3]))) <= $signed(65'(pk2[iy[2:0]])))) continue; oy[i] = (1'(pk2[iy[2:0]]) & (1'(r2[ix[3:0]]) >> 2'(tb[ix[0]][iy%3]))); end end
endmodule
