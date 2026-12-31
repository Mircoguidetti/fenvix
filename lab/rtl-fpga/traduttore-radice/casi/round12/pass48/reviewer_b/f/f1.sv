module t(input logic clk, input logic [7:0] a, input logic signed [7:0] s, input logic [3:0] n, input logic [15:0] w, input logic [2:0] k, input logic z, input logic o, output logic [65:0] y);
logic [7:0] p0,p1; always_comb {<<8{p0,p1}} = w;
 logic [$bits(16'hefbe)-1:0] r0; assign r0 = {p0,p1}; assign y[0] = r0 == (16'hefbe);
logic [3:0] q0; logic [11:0] q1; always_comb {<<4{q0,q1}} = w;
 logic [$bits(16'hfeeb)-1:0] r1; assign r1 = {q0,q1}; assign y[1] = r1 == (16'hfeeb);
logic [2:0] g0; always_comb {>>{g0}} = 3'(n);
 logic [$bits(3'd1)-1:0] r2; assign r2 = g0; assign y[2] = r2 == (3'd1);

 logic [$bits(8'hdb)-1:0] r3; assign r3 = s >>> 1; assign y[3] = r3 == (8'hdb);

 logic [$bits(8'h5b)-1:0] r4; assign r4 = (s >>> 1) + z; assign y[4] = r4 == (8'h5b);

 logic [$bits(16'hffdb)-1:0] r5; assign r5 = 16'(s >>> 1); assign y[5] = r5 == (16'hffdb);

 logic [$bits(16'h0ffb)-1:0] r6; assign r6 = 16'(s) >> 4; assign y[6] = r6 == (16'h0ffb);
logic signed [7:0] c1; always_comb begin c1 = s; c1 >>>= 2; end
 logic [$bits(8'hed)-1:0] r7; assign r7 = c1; assign y[7] = r7 == (8'hed);
logic signed [7:0] c2; always_comb begin c2 = s; c2 /= 2; end
 logic [$bits(8'hdc)-1:0] r8; assign r8 = c2; assign y[8] = r8 == (8'hdc);
logic signed [7:0] c3; always_comb begin c3 = s; c3 %= 10; end
 logic [$bits(8'hfd)-1:0] r9; assign r9 = c3; assign y[9] = r9 == (8'hfd);
logic [7:0] c4; always_comb begin c4 = a; c4 -= 8'd200; end
 logic [$bits(8'hef)-1:0] r10; assign r10 = c4; assign y[10] = r10 == (8'hef);

 logic [$bits(1'b1)-1:0] r11; assign r11 = s inside {[-100:-50]}; assign y[11] = r11 == (1'b1);

 logic [$bits(1'b1)-1:0] r12; assign r12 = k inside {3'b1?1}; assign y[12] = r12 == (1'b1);

 logic [$bits(1'b1)-1:0] r13; assign r13 = n inside {4'd1,[4'd8:4'd9]}; assign y[13] = r13 == (1'b1);
logic [7:0] ar[4]; always_comb foreach (ar[i]) ar[i] = a + 8'(i);
 logic [$bits(1'b1)-1:0] r14; assign r14 = 1'b1; assign y[14] = r14 == (1'b1);

 logic [$bits(1'b1)-1:0] r15; assign r15 = 1'b1; assign y[15] = r15 == (1'b1);

 logic [$bits(1'b1)-1:0] r16; assign r16 = 1'b1; assign y[16] = r16 == (1'b1);

 logic [$bits(1'b1)-1:0] r17; assign r17 = 1'b1; assign y[17] = r17 == (1'b1);

 logic [$bits(1'b1)-1:0] r18; assign r18 = 1'b1; assign y[18] = r18 == (1'b1);
typedef enum logic [2:0] {A0=3'd1,A1,A2=3'd6} et; et ev; always_comb ev = et'(3'd2);
 logic [$bits(3'd6)-1:0] r19; assign r19 = ev.next(); assign y[19] = r19 == (3'd6);

 logic [$bits(3'd1)-1:0] r20; assign r20 = ev.prev(); assign y[20] = r20 == (3'd1);

 logic [$bits(3'd6)-1:0] r21; assign r21 = ev.last(); assign y[21] = r21 == (3'd6);

 logic [$bits(32'd3)-1:0] r22; assign r22 = ev.num(); assign y[22] = r22 == (32'd3);

 logic [$bits(1'b1)-1:0] r23; assign r23 = ev == A1; assign y[23] = r23 == (1'b1);
typedef struct packed {logic [3:0] h; logic signed [3:0] l;} sp; sp sv; always_comb sv = '{l:-4'sd3, h:n};
 logic [$bits(8'h9d)-1:0] r24; assign r24 = sv; assign y[24] = r24 == (8'h9d);

 logic [$bits(1'b1)-1:0] r25; assign r25 = sv.l < 0; assign y[25] = r25 == (1'b1);

 logic [$bits(8'hfd)-1:0] r26; assign r26 = 8'(sv.l); assign y[26] = r26 == (8'hfd);

 logic [$bits(4'h6)-1:0] r27; assign r27 = sv.l + sv.h; assign y[27] = r27 == (4'h6);
sp [1:0] sq; always_comb begin sq = '{default:'{h:4'd2,l:4'd3}}; sq[1].h = n; end
 logic [$bits(16'h9323)-1:0] r28; assign r28 = sq; assign y[28] = r28 == (16'h9323);
logic [3:0] ix; logic [15:0] im; always_comb begin ix = 0; im = 0; im[ix++] = 1; im[ix++] = 1; im[++ix] = 1; end
 logic [$bits(20'h3000b)-1:0] r29; assign r29 = {ix,im}; assign y[29] = r29 == (20'h3000b);
logic [7:0] x1,x2; always_comb begin x2 = (x1 = a) + 8'd1; end
 logic [$bits(16'hb7b8)-1:0] r30; assign r30 = {x1,x2}; assign y[30] = r30 == (16'hb7b8);
logic signed [3:0] m1; assign m1 = -4'sd8;
 logic [$bits(4'h8)-1:0] r31; assign r31 = -m1; assign y[31] = r31 == (4'h8);

 logic [$bits(8'h08)-1:0] r32; assign r32 = 8'(-m1); assign y[32] = r32 == (8'h08);

 logic [$bits(4'h0)-1:0] r33; assign r33 = m1 * m1; assign y[33] = r33 == (4'h0);

 logic [$bits(4'h0)-1:0] r34; assign r34 = m1 <<< 1; assign y[34] = r34 == (4'h0);

 logic [$bits(1'b0)-1:0] r35; assign r35 = {m1} < 4'sd0; assign y[35] = r35 == (1'b0);
let mx(p,q) = p > q ? p : q;
 logic [$bits(8'd200)-1:0] r36; assign r36 = mx(a, 8'd200); assign y[36] = r36 == (8'd200);
logic [15:0] ds; always_comb begin ds = 0; for (int i = 1; i < 16; i *= 2) ds[i] = 1; end
 logic [$bits(16'h0116)-1:0] r37; assign r37 = ds; assign y[37] = r37 == (16'h0116);
logic [3:0] rp; always_comb begin rp = 0; repeat (n[2:0]+3) rp += 1; end
 logic [$bits(4'd4)-1:0] r38; assign r38 = rp; assign y[38] = r38 == (4'd4);
logic [7:0] cs1; always_comb case (s) -73: cs1 = 1; 183: cs1 = 2; default: cs1 = 3; endcase
 logic [$bits(8'd1)-1:0] r39; assign r39 = cs1; assign y[39] = r39 == (8'd1);
logic [7:0] cs2; always_comb case (s) 9'd439: cs2 = 1; 9'd183: cs2 = 2; default: cs2 = 3; endcase
 logic [$bits(8'd2)-1:0] r40; assign r40 = cs2; assign y[40] = r40 == (8'd2);
logic [7:0] cs3; always_comb casez (a) 8'b1???_?111: cs3 = 1; default: cs3 = 2; endcase
 logic [$bits(8'd1)-1:0] r41; assign r41 = cs3; assign y[41] = r41 == (8'd1);
wire signed [8:0] ws = {z,a} - 9'd200;
 logic [$bits(9'h1fb)-1:0] r42; assign r42 = ws >>> 2; assign y[42] = r42 == (9'h1fb);

 logic [$bits(9'h07b)-1:0] r43; assign r43 = ws[8:0] >>> 2; assign y[43] = r43 == (9'h07b);
localparam logic [3:0] LP = 20;
 logic [$bits(4'd4)-1:0] r44; assign r44 = LP; assign y[44] = r44 == (4'd4);
localparam LQ = 8'd250 + 8'd10;
 logic [$bits(8'd4)-1:0] r45; assign r45 = LQ; assign y[45] = r45 == (8'd4);
localparam int LR = 8'd250 + 8'd10;
 logic [$bits(32'd260)-1:0] r46; assign r46 = LR; assign y[46] = r46 == (32'd260);

 logic [$bits(8'hff)-1:0] r47; assign r47 = byte'(16'h1ff); assign y[47] = r47 == (8'hff);

 logic [$bits(16'hff80)-1:0] r48; assign r48 = shortint'(byte'(8'h80)); assign y[48] = r48 == (16'hff80);

 logic [$bits(-32'd17)-1:0] r49; assign r49 = int'(a) - int'(8'd200); assign y[49] = r49 == (-32'd17);

 logic [$bits(9'h0b7)-1:0] r50; assign r50 = unsigned'(s) + 9'd0; assign y[50] = r50 == (9'h0b7);

 logic [$bits(1'b1)-1:0] r51; assign r51 = w[4 +: 4] == w[7 -: 4]; assign y[51] = r51 == (1'b1);

 logic [$bits(4'hb)-1:0] r52; assign r52 = w[n -: 4]; assign y[52] = r52 == (4'hb);

 logic [$bits(3'd7)-1:0] r53; assign r53 = w[k*2 +: 3]; assign y[53] = r53 == (3'd7);

 logic [$bits(4'he)-1:0] r54; assign r54 = {w}[11:8]; assign y[54] = r54 == (4'he);

 logic [$bits(16'hffff)-1:0] r55; assign r55 = '1 + 16'd0; assign y[55] = r55 == (16'hffff);

 logic [$bits(16'hffff)-1:0] r56; assign r56 = 16'(z) + '1; assign y[56] = r56 == (16'hffff);

 logic [$bits(1'b1)-1:0] r57; assign r57 = a == 'hb7; assign y[57] = r57 == (1'b1);

 logic [$bits(1'b1)-1:0] r58; assign r58 = a === 8'hb7; assign y[58] = r58 == (1'b1);

 logic [$bits(1'b1)-1:0] r59; assign r59 = a ==? 8'b1x11_xx11; assign y[59] = r59 == (1'b1);

 logic [$bits(1'b1)-1:0] r60; assign r60 = a !=? 8'b0xxx_xxxx; assign y[60] = r60 == (1'b1);

 logic [$bits(4'd2)-1:0] r61; assign r61 = 4'(n + 4'd9); assign y[61] = r61 == (4'd2);

 logic [$bits(5'd18)-1:0] r62; assign r62 = 5'(n + n); assign y[62] = r62 == (5'd18);

 logic [$bits(4'd2)-1:0] r63; assign r63 = {n + n}; assign y[63] = r63 == (4'd2);

 logic [$bits(4'd1)-1:0] r64; assign r64 = (n + n) >> 1; assign y[64] = r64 == (4'd1);

 logic [$bits(32'd9)-1:0] r65; assign r65 = (n + n) / 2; assign y[65] = r65 == (32'd9);
endmodule
