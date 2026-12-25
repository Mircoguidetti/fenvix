package pk; typedef enum logic [1:0] {S0,S1,S2,S3} st_e; typedef struct packed { logic v; logic [4:0] a; logic [7:0] d; logic [5:0] c; } s_t;
 function automatic logic [32:0] f0(input logic [32:0] x, y); logic [32:0] r; r = '0; case (x[1:0]) 2'd0: r = y; 2'd1: r = {y[31:0], y[32]}; 2'd2: r = $signed(x) >>> y[2:0]; default: r = x * y; endcase return r; endfunction
 function automatic void upd(input s_t x, output s_t y); y = x; y.d = x.d + 1'b1; y.v = ~x.v | (x.c == '0); if (x.a[0]) y.a = x.a ^ '1; endfunction
endpackage
module sub #(parameter W=8, D=4, K=1)(input logic clk, rst_n, en, input logic [W-1:0] d, output logic [W-1:0] q, output logic [D-1:0] vld); logic [W-1:0] m[2**$clog2(D)]; logic [$clog2(D):0] w, r; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin w<='0; r<='0; end else begin if (en) begin m[w[$clog2(D)-1:0]]<=d; w<=w+1'b1; end if (d[0]&&w!=r) r<=r+1'b1; end assign q=m[r[$clog2(D)-1:0]]; assign vld=D'(w-r+K); endmodule
module t import pk::*; (input logic clk, rst_n, input logic [39:0] i0, input logic [3:0] i1, input logic [31:0] i2, input s_t is_, input logic [3:0] ix, iy, output logic [71:0] oq, output s_t os, output logic [63:0] ox, output logic [7:0] oy);
 logic [6:0] r0;
 logic [7:0] r1;
 logic [8:0] r2;
 logic [16:0] r3;
 s_t sr, sn; st_e st, stn; logic [32:0] arr [8]; logic [3:0][15:0] pk2; logic [32:0] tb [2][8]; logic [71:0] sq; logic [3:0] sv; int cnt;
 always_comb begin sn = sr; stn = st; unique case (st) S0: if ((1'(st) ^ (1'(i1[ix[1:0]]) << 2'(pk2)))) stn = S1; S1: begin sn.d = 8'({27'(pk2[1]), 37'(tb[ix[0]][iy%8])} >= 64'(signed'(17'(pk2[56+:7])))); stn = (1'(|17'(r1)) - (1'(r0) + 1'(iy))) ? S2 : S3; end S2: begin sn.a = sn.a + (1'(f0(33'(tb[ix[0]][iy%8]), 33'(sr.c))) ? 5'(f0(33'(pk2), 33'(r0))) : (5'(r2) ^ 5'(iy))); if (sn.a[0]) stn = S0; else sn.v = 1'b1; end S3: begin upd(sr, sn); if (1'(r1[0+:8])) stn = st_e'(2'($signed((1'(sr[ix[3:0]]) & 1'(sv))) > $signed((1'(st) << 2'(pk2[iy[1:0]]))))); end endcase end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S0; sr <= '{v:1'b0, d:8'h14, default:'0}; end else begin st <= stn; sr <= sn; if (1'(r2)) sr.c <= {(3'(tb[ix[0]][iy%8]) << 4'(st)), (3'(sq[36+:20]) + 3'(r0[0+:4]))}; end
 logic [6:0] r0_n; always_comb begin r0_n = r0; if ((1'($signed(1'(i0)) >>> 3'(i1[iy[1:0]])) ? (1'(r2) | 1'(pk2[iy[1:0]])) : 1'(100'(tb[ix[0]][iy%8]) != 100'(pk2[iy[1:0]])))) r0_n = 7'(is_); else for (int i=0;i<7;i++) if (iy == i) r0_n[i] = ~r0_n[i]; end always_ff @(posedge clk) r0 <= r0_n;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) r1 <= 8'hff; else begin logic [7:0] t; t = r1; for (int i=0;i<2;i++) begin if (ix[i%4]) t[i] = 1'(is_.a); else t = t ^ (8'($signed(8'(iy)) >>> 3'(sv[iy[1:0]])) | 8'(r1)); end r1 <= t; end
 logic [8:0] r2_n; always_comb begin r2_n = r2; if (1'(is_)) r2_n = 9'(i0[7+:30]); else for (int i=0;i<8;i++) if (iy == i) r2_n[i] = ~r2_n[i]; end always_ff @(posedge clk or negedge rst_n) if (!rst_n) r2 <= 9'h0; else r2 <= r2_n;
 logic [16:0] r3_n; always_comb begin r3_n = r3; if (1'($signed((40'(tb[ix[0]][iy%8]) * 40'(tb[ix[0]][iy%8]))) <= $signed(40'(7'(st) < 7'(pk2[5+:3]))))) r3_n = (17'(arr[5]) << (3'(st) & 3'(sr.c))); else for (int i=0;i<8;i++) if (iy == i) r3_n[i] = ~r3_n[i]; end always_ff @(posedge clk) r3 <= r3_n;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) arr <= '{default:'0}; else begin for (int i=0;i<8;i++) if (i == ix) arr[i] <= ((33'(pk2[iy[1:0]]) & 33'(pk2[iy[1:0]])) << (1'(sr.d) ? 3'(i0) : 3'(i0[iy[3:0]]))); else if ((1'(32'(st[0+:2]) < 32'(is_)) ^ (1'(ix) | 1'(st)))) arr[i] <= arr[(i+1)%8]; end
 for (genvar g=0;g<4;g++) begin : gp if (g%2==0) assign pk2[g] = 16'($signed(96'(i0[8+:23])) <= $signed(96'(i0[9+:24]))); else assign pk2[g] = pk2[g-1] + 16'(g) + (1'(sr) ? 16'(i2) : 16'(i2[16+:4])); end
 always_comb begin for (int i=0;i<2;i++) for (int j=0;j<8;j++) tb[i][j] = i==0 ? arr[j] : arr[7-j] ^ 33'(j); if (ix[3]) tb[iy[0]][ix%8] = 33'h1ffffffff; end
 sub #(.W(72), .D(4), .K(3)) u(.clk, .rst_n, .en(1'(i2)), .d(72'($signed((40'(i1[0+:1]) | 40'(sr.c))) > $signed((1'(pk2[iy[1:0]]) ? 40'(pk2[48+:16]) : 40'(arr[5]))))), .q(sq), .vld(sv));
 always_ff @(posedge clk) if (!rst_n) cnt <= 0; else cnt <= cnt + int'(3'(tb[ix[0]][iy%8])) - 2; assign oq = sq; assign os = sn; assign ox = 64'(r3) + 64'(cnt); always_comb begin oy = 8'hff; foreach (oy[i]) begin if (ix[i%4] && 1'(f0(33'(|70'(i0[ix[3:0]])), 33'h18181650))) continue; oy[i] = ((1'(arr[ix%8]) & 1'(st)) ? 1'(63'(arr[ix%8]) == 63'(r1[2+:3])) : 1'h0); end end
endmodule
