module t(input logic clk, input logic [7:0] a, input logic signed [7:0] s, input logic [3:0] n, input logic [15:0] w, input logic [2:0] k, input logic z, input logic o, output logic [107:0] y);
logic [7:0] ar[4]; always_comb foreach (ar[i]) ar[i] = a + 8'(i); logic [7:0] br[4]; always_comb begin br[0:1] = ar[2:3]; br[2:3] = ar[0:1]; end
 logic [$bits(32'hb9bab7b8)-1:0] r0; assign r0 = {br[0],br[1],br[2],br[3]}; assign y[0] = r0 == (32'hb9bab7b8);
logic [7:0] dr[4]; always_comb dr = o ? br : ar;
 logic [$bits(16'hb9b8)-1:0] r1; assign r1 = {dr[0],dr[3]}; assign y[1] = r1 == (16'hb9b8);

 logic [$bits(1'b1)-1:0] r2; assign r2 = br != ar; assign y[2] = r2 == (1'b1);
logic [0:3][3:0] pk; always_comb begin pk = w; pk[1] = 4'd1; end
 logic [$bits(16'hb1ef)-1:0] r3; assign r3 = pk; assign y[3] = r3 == (16'hb1ef);

 logic [$bits(8'hef)-1:0] r4; assign r4 = pk[2:3]; assign y[4] = r4 == (8'hef);

 logic [$bits(32'd0)-1:0] r5; assign r5 = $left(pk); assign y[5] = r5 == (32'd0);

 logic [$bits(32'd4)-1:0] r6; assign r6 = $size(pk,2); assign y[6] = r6 == (32'd4);

 logic [$bits(-32'd1)-1:0] r7; assign r7 = $increment(pk); assign y[7] = r7 == (-32'd1);

 logic [$bits(32'd4)-1:0] r8; assign r8 = $bits(pk[0]); assign y[8] = r8 == (32'd4);
function automatic logic [7:0] fd(input logic [7:0] x, input logic [7:0] y = 8'd3, input int m = 2); return x * y + 8'(m); endfunction
 logic [$bits(8'd32)-1:0] r9; assign r9 = fd(.x(8'(n)), .m(5)); assign y[9] = r9 == (8'd32);

 logic [$bits(8'd29)-1:0] r10; assign r10 = fd(8'(n)); assign y[10] = r10 == (8'd29);

 logic [$bits(1'b1)-1:0] r11; assign r11 = $signed({1'b0,a}) > s; assign y[11] = r11 == (1'b1);

 logic [$bits(1'b0)-1:0] r12; assign r12 = a > s; assign y[12] = r12 == (1'b0);

 logic [$bits(9'h1b7)-1:0] r13; assign r13 = {z,a} + {o,8'h0}; assign y[13] = r13 == (9'h1b7);

 logic [$bits(8'h1b)-1:0] r14; assign r14 = (a + 8'h80) >> 1; assign y[14] = r14 == (8'h1b);

 logic [$bits(9'h09b)-1:0] r15; assign r15 = (a + 9'h80) >> 1; assign y[15] = r15 == (9'h09b);

 logic [$bits(8'h1b)-1:0] r16; assign r16 = {a + 8'h80} >> 1; assign y[16] = r16 == (8'h1b);

 logic [$bits(3'd3)-1:0] r17; assign r17 = -(k); assign y[17] = r17 == (3'd3);

 logic [$bits(8'hfb)-1:0] r18; assign r18 = 8'(-k); assign y[18] = r18 == (8'hfb);

 logic [$bits(1'b0)-1:0] r19; assign r19 = (n - 4'd10) < 4'd3; assign y[19] = r19 == (1'b0);

 logic [$bits(1'b0)-1:0] r20; assign r20 = (n - 10) < 3; assign y[20] = r20 == (1'b0);

 logic [$bits(1'b1)-1:0] r21; assign r21 = (int'(n) - 10) < 3; assign y[21] = r21 == (1'b1);

 logic [$bits(32'd32)-1:0] r22; assign r22 = 2 ** k; assign y[22] = r22 == (32'd32);

 logic [$bits(8'hd1)-1:0] r23; assign r23 = s ** 2; assign y[23] = r23 == (8'hd1);

 logic [$bits(-32'd8)-1:0] r24; assign r24 = (-2) ** 3; assign y[24] = r24 == (-32'd8);

 logic [$bits(32'd0)-1:0] r25; assign r25 = 2 ** -1; assign y[25] = r25 == (32'd0);

 logic [$bits(4'd1)-1:0] r26; assign r26 = n ** 2; assign y[26] = r26 == (4'd1);

 logic [$bits(32'd4)-1:0] r27; assign r27 = $clog2(n); assign y[27] = r27 == (32'd4);

 logic [$bits(32'd13)-1:0] r28; assign r28 = $countones(w); assign y[28] = r28 == (32'd13);

 logic [$bits(1'b1)-1:0] r29; assign r29 = $onehot(k & 3'd4); assign y[29] = r29 == (1'b1);

 logic [$bits(1'b1)-1:0] r30; assign r30 = $onehot0(3'(z)); assign y[30] = r30 == (1'b1);

 logic [$bits(1'b1)-1:0] r31; assign r31 = 1'b1; assign y[31] = r31 == (1'b1);

 logic [$bits(16'hffb7)-1:0] r32; assign r32 = o ? s : 16'sd0; assign y[32] = r32 == (16'hffb7);

 logic [$bits(16'h00b7)-1:0] r33; assign r33 = o ? s : 16'd0; assign y[33] = r33 == (16'h00b7);

 logic [$bits(8'h55)-1:0] r34; assign r34 = {4{z,o}}; assign y[34] = r34 == (8'h55);

 logic [$bits(1'b0)-1:0] r35; assign r35 = &n | ^n; assign y[35] = r35 == (1'b0);

 logic [$bits(1'b1)-1:0] r36; assign r36 = !a || !z; assign y[36] = r36 == (1'b1);

 logic [$bits(1'b1)-1:0] r37; assign r37 = ~|z; assign y[37] = r37 == (1'b1);

 logic [$bits(8'he8)-1:0] r38; assign r38 = s / 8'sd3; assign y[38] = r38 == (8'he8);

 logic [$bits(8'hff)-1:0] r39; assign r39 = s % 8'sd3; assign y[39] = r39 == (8'hff);

 logic [$bits(8'd61)-1:0] r40; assign r40 = s / 8'd3; assign y[40] = r40 == (8'd61);

 logic [$bits(32'd0)-1:0] r41; assign r41 = a / -1; assign y[41] = r41 == (32'd0);

 logic [$bits(8'd91)-1:0] r42; assign r42 = $unsigned(s) / 8'd2; assign y[42] = r42 == (8'd91);
task automatic tk(input logic [3:0] i, output logic [7:0] q, inout logic [3:0] c); q = {c,i}; c = c + i; endtask logic [7:0] tq; logic [3:0] tc; always_comb begin tc = 3; tk(n, tq, tc); tk(.c(tc), .i(4'd1), .q(tq)); end
 logic [$bits(12'hc1d)-1:0] r43; assign r43 = {tq,tc}; assign y[43] = r43 == (12'hc1d);
typedef logic [3:0] nib_t [2]; function automatic nib_t sp2(input logic [7:0] x); sp2[0] = x[3:0]; sp2[1] = x[7:4]; endfunction nib_t nb; always_comb nb = sp2(a);
 logic [$bits(8'h7b)-1:0] r44; assign r44 = {nb[0],nb[1]}; assign y[44] = r44 == (8'h7b);
logic [2:0][1:0][3:0] m3; always_comb begin m3 = '0; m3[1] = 8'h5a; m3[2][0][3:2] = 2'b11; m3[0][1][k[1:0]] = 1; end
 logic [$bits(24'h0c5a20)-1:0] r45; assign r45 = m3; assign y[45] = r45 == (24'h0c5a20);
logic [1:0][3:0] u2 [2]; always_comb begin u2 = '{8'h12, '{4'h3,4'h4}}; end
 logic [$bits(16'h1234)-1:0] r46; assign r46 = {u2[0],u2[1]}; assign y[46] = r46 == (16'h1234);

 logic [$bits(4'h4)-1:0] r47; assign r47 = u2[1][0]; assign y[47] = r47 == (4'h4);
logic [7:0] g8; always_comb begin g8 = 8'hff; {g8[6:4], g8[1]} = 4'b0100; end
 logic [$bits(8'had)-1:0] r48; assign r48 = g8; assign y[48] = r48 == (8'had);
logic [7:0] u8; always_comb begin u8 = 0; for (int i = 7, j = 0; i > j; i--, j++) u8[i] = a[j]; end
 logic [$bits(8'he0)-1:0] r49; assign r49 = u8; assign y[49] = r49 == (8'he0);
logic [3:0] w4; always_comb begin int i; i = 0; w4 = 0; while (1) begin if (i == 3) break; i++; if (i == 2) continue; w4[i] = 1; end end
 logic [$bits(4'ha)-1:0] r50; assign r50 = w4; assign y[50] = r50 == (4'ha);
logic [4:0] fc; function automatic logic [4:0] ffz(logic [15:0] v); foreach (v[i]) if (!v[i]) return 5'(i); return 16; endfunction assign fc = ffz(w);
 logic [$bits(5'd14)-1:0] r51; assign r51 = fc; assign y[51] = r51 == (5'd14);
logic [15:0] pw; for (genvar i = 1; i < 16; i = i * 2) begin : pg assign pw[i] = 1'b1; end for (genvar i=0;i<16;i++) if ((i & (i-1)) != 0 || i == 0) assign pw[i] = i[0];
 logic [$bits(16'haabe)-1:0] r52; assign r52 = pw; assign y[52] = r52 == (16'haabe);
logic [7:0] ns; always_comb begin : blk logic [7:0] ns_; ns_ = a; begin : inner logic [7:0] ns_; ns_ = 8'd1; ns = ns_; end ns = ns + ns_; end
 logic [$bits(8'hb8)-1:0] r53; assign r53 = ns; assign y[53] = r53 == (8'hb8);
typedef union packed {logic [15:0] h; struct packed {logic [7:0] u, l;} b;} un; un uu; always_comb begin uu.h = w; uu.b.u = 8'h12; end
 logic [$bits(16'h12ef)-1:0] r54; assign r54 = uu.h; assign y[54] = r54 == (16'h12ef);
logic signed [3:0] sa4 = -4'sd3;
 logic [$bits(4'h6)-1:0] r55; assign r55 = sa4 + n; assign y[55] = r55 == (4'h6);

 logic [$bits(-32'd6)-1:0] r56; assign r56 = sa4 * 2; assign y[56] = r56 == (-32'd6);

 logic [$bits(4'h6)-1:0] r57; assign r57 = sa4 >> 1; assign y[57] = r57 == (4'h6);

 logic [$bits(4'he)-1:0] r58; assign r58 = sa4 >>> 1; assign y[58] = r58 == (4'he);

 logic [$bits(1'b0)-1:0] r59; assign r59 = sa4 < n; assign y[59] = r59 == (1'b0);

 logic [$bits(1'b1)-1:0] r60; assign r60 = sa4 < 5; assign y[60] = r60 == (1'b1);

 logic [$bits(1'b0)-1:0] r61; assign r61 = {sa4} < 5; assign y[61] = r61 == (1'b0);

 logic [$bits(1'b0)-1:0] r62; assign r62 = sa4[3:0] < 5; assign y[62] = r62 == (1'b0);

 logic [$bits(1'b0)-1:0] r63; assign r63 = sa4 == 13; assign y[63] = r63 == (1'b0);

 logic [$bits(1'b1)-1:0] r64; assign r64 = sa4 == 4'd13; assign y[64] = r64 == (1'b1);

 logic [$bits(5'h0d)-1:0] r65; assign r65 = sa4 + 5'd0; assign y[65] = r65 == (5'h0d);

 logic [$bits(5'h1d)-1:0] r66; assign r66 = sa4 + 5'sd0; assign y[66] = r66 == (5'h1d);

 logic [$bits(4'hd)-1:0] r67; assign r67 = (sa4 + sa4) >>> 1; assign y[67] = r67 == (4'hd);

 logic [$bits(6'h0d)-1:0] r68; assign r68 = o ? sa4 : 4'd0 + 6'd0; assign y[68] = r68 == (6'h0d);

 logic [$bits(6'h3d)-1:0] r69; assign r69 = 6'(o ? sa4 : 4'sd0); assign y[69] = r69 == (6'h3d);

 logic [$bits(1'b0)-1:0] r70; assign r70 = &{sa4,o}; assign y[70] = r70 == (1'b0);

 logic [$bits(1'b1)-1:0] r71; assign r71 = ^sa4; assign y[71] = r71 == (1'b1);

 logic [$bits(8'h0d)-1:0] r72; assign r72 = sa4 & 8'hff; assign y[72] = r72 == (8'h0d);

 logic [$bits(8'hfd)-1:0] r73; assign r73 = sa4 | 8'sh0; assign y[73] = r73 == (8'hfd);

 logic [$bits(8'h02)-1:0] r74; assign r74 = ~sa4 + 8'sd0; assign y[74] = r74 == (8'h02);

 logic [$bits(8'hf6)-1:0] r75; assign r75 = ~n + 8'd0; assign y[75] = r75 == (8'hf6);

 logic [$bits(8'hf7)-1:0] r76; assign r76 = -n + 8'd0; assign y[76] = r76 == (8'hf7);

 logic [$bits(8'h00)-1:0] r77; assign r77 = !n + 8'd0; assign y[77] = r77 == (8'h00);

 logic [$bits(6'h1c|6'h20 & 6'h0)-1:0] r78; assign r78 = {2'b11, n} >>> 1; assign y[78] = r78 == (6'h1c|6'h20 & 6'h0);

 logic [$bits(6'h3c)-1:0] r79; assign r79 = $signed({2'b11, n}) >>> 1; assign y[79] = r79 == (6'h3c);

 logic [$bits(4'h0)-1:0] r80; assign r80 = n << 4; assign y[80] = r80 == (4'h0);

 logic [$bits(8'h90)-1:0] r81; assign r81 = n << 4 | 8'd0; assign y[81] = r81 == (8'h90);

 logic [$bits(4'h0)-1:0] r82; assign r82 = (n << 4) >> 4; assign y[82] = r82 == (4'h0);

 logic [$bits(8'h90)-1:0] r83; assign r83 = 8'(n << 4); assign y[83] = r83 == (8'h90);

 logic [$bits(4'h0)-1:0] r84; assign r84 = {n << 4}; assign y[84] = r84 == (4'h0);

 logic [$bits(4'h4)-1:0] r85; assign r85 = n << 3'd1 << 1; assign y[85] = r85 == (4'h4);

 logic [$bits(4'hb)-1:0] r86; assign r86 = a[7:4] > a[3:0] ? a[7:4] : a[3:0]; assign y[86] = r86 == (4'hb);

 logic [$bits(8'hcf)-1:0] r87; assign r87 = w[15 -: 8] - w[0 +: 8]; assign y[87] = r87 == (8'hcf);

 logic [$bits(16'hffcf)-1:0] r88; assign r88 = (w[15:8] - w[7:0]) & 16'hffff; assign y[88] = r88 == (16'hffcf);

 logic [$bits(8'h82)-1:0] r89; assign r89 = w[7:0] * w[15:8]; assign y[89] = r89 == (8'h82);

 logic [$bits(16'hb182)-1:0] r90; assign r90 = 16'(w[7:0]) * w[15:8]; assign y[90] = r90 == (16'hb182);

 logic [$bits(1'b1)-1:0] r91; assign r91 = a <= 8'd200 && n >= 4'd9; assign y[91] = r91 == (1'b1);

 logic [$bits(1'b0)-1:0] r92; assign r92 = a -> z; assign y[92] = r92 == (1'b0);

 logic [$bits(1'b1)-1:0] r93; assign r93 = z <-> z; assign y[93] = r93 == (1'b1);

 logic [$bits(4'd1)-1:0] r94; assign r94 = n % 4'd4; assign y[94] = r94 == (4'd1);

 logic [$bits(-32'd3)-1:0] r95; assign r95 = -8'sd7 / 2; assign y[95] = r95 == (-32'd3);

 logic [$bits(-32'd1)-1:0] r96; assign r96 = -8'sd7 % 2; assign y[96] = r96 == (-32'd1);

 logic [$bits(32'd2147483644)-1:0] r97; assign r97 = -8'd7 / 2; assign y[97] = r97 == (32'd2147483644);
parameter logic [7:0] TB [4] = '{8'd9, 8'd8, 8'd7, 8'd6};
 logic [$bits(8'd8)-1:0] r98; assign r98 = TB[k[1:0]]; assign y[98] = r98 == (8'd8);
localparam logic [3:0][7:0] TP = {8'd9, 8'd8, 8'd7, 8'd6};
 logic [$bits(8'd7)-1:0] r99; assign r99 = TP[k[1:0]]; assign y[99] = r99 == (8'd7);
localparam int TI [2][2] = '{'{1,2},'{3,4}};
 logic [$bits(32'd4)-1:0] r100; assign r100 = TI[1][k[0]]; assign y[100] = r100 == (32'd4);
wire [7:0] cz; assign cz[3:0] = n, cz[7:4] = ~n;
 logic [$bits(8'h69)-1:0] r101; assign r101 = cz; assign y[101] = r101 == (8'h69);
logic [3:0] mn; always_comb unique case (1'b1) k[0]: mn = 1; k[1]: mn = 2; default: mn = 0; endcase
 logic [$bits(4'd1)-1:0] r102; assign r102 = mn; assign y[102] = r102 == (4'd1);
logic [7:0] h1; always_comb begin h1 = a; h1[3:0] ^= 4'hf; h1 = h1 <<< 1; h1 |= 8'd1; h1 ^= {8{o}}; end
 logic [$bits(8'h8e)-1:0] r103; assign r103 = h1; assign y[103] = r103 == (8'h8e);
logic [31:0] st1 = "AB";
 logic [$bits(32'h00004142)-1:0] r104; assign r104 = st1; assign y[104] = r104 == (32'h00004142);
localparam string SS = "abc";
 logic [$bits(32'd3)-1:0] r105; assign r105 = SS.len(); assign y[105] = r105 == (32'd3);

 logic [$bits(1'b1)-1:0] r106; assign r106 = SS == "abc"; assign y[106] = r106 == (1'b1);

 logic [$bits(8'h62)-1:0] r107; assign r107 = "a" + 8'd1; assign y[107] = r107 == (8'h62);
endmodule
