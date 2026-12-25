//C clk=2@0 rn
module c736000000(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [7:0] out0, output [15:0] out1, output [0:0] out2, output [0:0] out3);
function automatic logic [7:0] f1(input logic [7:0] x); int j; j = 0; while (j < 8) begin f1[j] = x[7-j]; j++; end endfunction
logic [7:0] o2; assign o2 = f1(((~w[9+:8]) - s));
logic [15:0] m3 [2]; logic [1:0] wp4, rp5; wire q6f = (wp4=={~rp5[1],rp5[0:0]}), q6e = wp4==rp5; wire [15:0] q6=m3[rp5[0:0]];
always @(posedge clk) begin if (({{11{1'b1}},e} >= 12'($signed({{4{1'b1}},e}) * $signed({{3{1'b1}},e}))) && !q6f) begin wp4<=wp4+1'b1; m3[wp4[0:0]] <= (~16'(w[b[1+:3]])); end if (s[0] && !q6e) rp5<=rp5+1'b1; end
assign out0 = o2;
assign out1 = q6;
assign out2 = q6f;
assign out3 = q6e;
endmodule

//C clk=2@0 rn
module c736000001(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [3:0] out0, output [7:0] out1);
logic [3:0] tb1 [2][4];
logic [3:0] q2; always_comb begin q2 = 0; for (int i=0;i<2;i++) q2 |= tb1[i][s[1+:2]]; end
function automatic logic [7:0] f3(input logic [7:0] x); f3 = 0; for (int i=0;i<8;i++) if (x[i]) f3 = 8'(i+1); endfunction
logic [7:0] o4, o4m [3];
always @(posedge clk) if ((^(~c[2+:2]))) tb1[0][d[8+:2]] <= (4'($signed({{6{1'b1}},e}) + $signed(w[43+:6])) ^ 4'($signed(s[2+:3]) >>> $signed(w[20+:6])));
always @(posedge clk) if (((d[1] ? b[3] : s[0]) ? (c[3] ? e : a[3]) : 1'($signed(a[5+:3]) - $signed(s[2+:6])))) tb1[1][c[0+:2]] <= ((w[38] ? b[3+:4] : b[1+:4]) ^ c);
always_ff @(posedge clk) o4m <= '{f3(8'($onehot((~d[4+:6])))), 8'd99, f3(o4m[0])}; assign o4 = o4m[{{1{1'b0}},e}];
assign out0 = q2;
assign out1 = o4;
endmodule

//C clk=2@0 rn
module c736000002(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [9:0] out0, output [9:0] out1, output [7:0] out2);
typedef struct packed { logic [2:0] f0; logic [2:0] f1; logic [3:0] f2; } t1; t1 sr2, sr2n;
logic dv3; logic [7:0] dv3q;
always_comb begin sr2n = sr2; sr2n.f1[2] = 1'd0; sr2n.f2 = ((a[2+:4] + c) & c); if (d[3]) sr2n = '{default:'0}; end
always @(posedge clk) sr2 <= sr2n;
always @(posedge clk or negedge rn) if (!rn) dv3 <= 0; else dv3 <= ~dv3 ^ s[7]; always @(posedge dv3 or negedge rn) if (!rn) dv3q <= 0; else dv3q <= dv3q + (~(b & w[37+:8]));
assign out0 = sr2;
assign out1 = sr2n;
assign out2 = dv3q;
endmodule

//C clk=2@0 rn
module c736000003(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [7:0] out0, output [0:0] out1, output [0:0] out2, output [7:0] out3);
logic [7:0] m1 [2]; logic [1:0] wp2, rp3; wire q4f = (wp2=={~rp3[1],rp3[0:0]}), q4e = wp2==rp3; wire [7:0] q4=m1[rp3[0:0]];
logic [7:0] tb5 [4][2];
logic [7:0] q6; always_comb begin q6 = 0; for (int i=0;i<4;i++) q6 ^= tb5[i][c[1]]; end
always_ff @(posedge clk or negedge rn) if (!rn) begin wp2<=0; rp3<=0; end else begin if ((1'd0 ? (!9'(e)) : a[7]) && !q4f) begin wp2<=wp2+1'b1; m1[wp2[0:0]] <= w[20+:8]; end if ((&(w[35+:2] * b[3+:2])) && !q4e) rp3<=rp3+1'b1; end
always @(posedge clk) if ((q4[4+:3] < 3'd4)) tb5[1][s[6]] <= (~(8'(q4e) - {{4{1'b0}},c}));
always @(negedge clk) if (((q4f ? {{4{1'b0}},s} : {{8{1'b1}},c}) == 12'($signed(q4[0+:3]) + $signed(c[1+:3])))) tb5[2][e] <= ((w[33] ? b : q4) * (a | 8'(q4e)));
always @(posedge clk) if (((q4[3] + q4[2]) >> d[10+:3])) tb5[3][q4e] <= (({{7{1'b1}},e} + {{7{1'b1}},q4f}) * (e ? 8'(c) : a));
assign out0 = q4;
assign out1 = q4f;
assign out2 = q4e;
assign out3 = q6;
endmodule

//C clk=2@0 rn
module c736000004(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [7:0] out0, output [11:0] out1);
function automatic logic [7:0] f1(input logic [7:0] x); unique casez (x) 8'b01??0??0: f1 = (~{w[18+:6],x[1+:2]}); 8'b0110???1: f1 = ~x; default: f1 = '1; endcase endfunction
logic [7:0] o2; assign o2 = f1({(a[0+:6] ^ d[6+:6]),(~c[1+:2])});
function automatic logic [11:0] f3(input logic [11:0] x); if (x[4]) return (x[5] ? 12'(c) : x); f3 = d[2+:12]; endfunction
logic [11:0] o4, o4m [3];
always_ff @(posedge clk) o4m <= '{f3((({{4{1'b1}},b} + {{4{1'b0}},o2}) ^ {{4{1'b1}},a})), 12'(a[c[2+:2]]), f3(o4m[0])}; assign o4 = o4m[a[6+:2]];
assign out0 = o2;
assign out1 = o4;
endmodule

//C clk=2@0 rn
module c736000005(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [7:0] out0, output [15:0] out1, output [15:0] out2, output [11:0] out3);
function automatic logic [7:0] f1(input logic [7:0] x); logic [7:0] t; t = x; for (int i=0;i<8;i++) begin if (t[0]) break; t = t >> 1; end return t ^ a; endfunction
logic [7:0] o2;
typedef struct packed { logic [3:0] f0; logic [3:0] f1; logic [7:0] f2; } t3; t3 sr4, sr4n;
function automatic logic [11:0] f5(input logic [11:0] x); if (x[6]) return (~12'(s)); f5 = (~12'($onehot0(sr4[5+:6]))); endfunction
logic [11:0] o6; assign o6 = f5(((~12'(c)) << sr4n[9+:3]));
always_comb begin o2 = w[57+:8]; if (b[1]) o2 = f1(o2); end
always_comb begin sr4n = sr4; if (((e ? {{4{1'b0}},o2} : 12'(s)) == 12'd1625)) sr4n.f2 = 8'd240; if (((d[10] >> a[2+:3]) ? (e * c[3]) : (s[2] << d[2+:3]))) sr4n.f0 = ((e * d[7]) ? {{3{1'b0}},e} : (s[0] ? d[7+:4] : o2[2+:4])); sr4n.f2 = ((w[63+:8] * a) * 8'(a[o2[3+:2]])); end
always_ff @(posedge clk or negedge rn) if (!rn) sr4 <= '{default:'1}; else sr4 <= sr4n;
assign out0 = o2;
assign out1 = sr4;
assign out2 = sr4n;
assign out3 = o6;
endmodule

//C clk=2@0 rn
module c736000006(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [3:0] out0, output [7:0] out1);
logic [3:0] tb1 [3][4];
logic [3:0] q2; always_comb begin q2 = 0; for (int i=0;i<3;i++) q2 += tb1[i][d[8+:2]]; end
logic dv3; logic [7:0] dv3q;
always @(posedge clk) if ((~&c[2+:2])) tb1[0][c[2+:2]] <= {(a[7] << 3'(e)),{a[4],{{1{1'b1}},e}}};
always @(posedge clk) if ((c[3] ^ w[16])) tb1[1][c[2+:2]] <= ((!a[4+:4]) ? w[43+:4] : (~d[0+:4]));
always @(posedge clk) if (1'd0) tb1[2][d[0+:2]] <= a[1+:4];
always @(posedge clk or negedge rn) if (!rn) dv3 <= 0; else dv3 <= ~dv3; always @(posedge dv3 or negedge rn) if (!rn) dv3q <= 0; else dv3q <= dv3q + ({{7{1'b0}},e} << q2[0+:3]);
assign out0 = q2;
assign out1 = dv3q;
endmodule

//C clk=2@0 rn
module c736000008(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [31:0] out0, output [15:0] out1, output [0:0] out2, output [0:0] out3);
logic [3:0][7:0] rf1 [8]; logic [31:0] q2;
logic [15:0] m3 [8]; logic [3:0] wp4, rp5; wire q6f = (wp4=={~rp5[3],rp5[2:0]}), q6e = wp4==rp5; wire [15:0] q6=m3[rp5[2:0]];
for (genvar i=0;i<4;i++) always @(posedge clk) if (d[1+i]) rf1[3'($signed(w[4+:3]) * $signed(w[1+:4]))][i] <= ((~d[1+:8]) >>> c[0+:3]);
assign q2 = rf1[3'd0];
always @(posedge clk) begin if (1'd0 && !q6f) begin wp4<=wp4+1'b1; m3[wp4[2:0]] <= ((w[50+:16] >>> d[7+:3]) | 16'($signed({{6{1'b0}},e}) >>> $signed(a[3+:4]))); end if (((q2[3] & s[5]) | (^{{8{1'b0}},e})) && !q6e) rp5<=rp5+1'b1; end
assign out0 = q2;
assign out1 = q6;
assign out2 = q6f;
assign out3 = q6e;
endmodule

//C clk=2@0 rn
module c736000009(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [7:0] out0, output [3:0] out1, output [5:0] out2, output [2:0] out3, output [7:0] out4, output [5:0] out5, output [2:0] out6);
logic [7:0] g1;
logic [3:0] tb2 [2][4];
logic [3:0] q3; always_comb begin q3 = 0; for (int i=0;i<2;i++) q3 |= tb2[i][c[2+:2]]; end
typedef enum logic [2:0] {T40=3'd5, T41=3'd6, T42=3'd3, T43=3'd1, T44=3'd4} t4; t4 st5, st5n; logic [5:0] o6;
logic dv7; logic [7:0] dv7q;
typedef enum logic [2:0] {T80=3'd4, T81=3'd2, T82=3'd7, T83=3'd0} t8; t8 st9, st9n; logic [5:0] o10;
always_ff @(negedge clk) if (!rn) g1[1:0] = 0; else begin if ((1'd1 | 1'($signed({{1{1'b1}},c}) + $signed(a[3+:3])))) g1[1:0] = ((a[0] ? b[5+:2] : s[6+:2]) ^ (w[4+:2] * s[5+:2])); if ((~(b[2] ? e : e))) g1[0] = ((a >= 8'(c)) + (b[3] + d[3])); end
always_ff @(negedge clk or negedge rn) if (!rn) g1[2:2] = 0; else begin if (1'd0) g1[2:2] = ((~d[6+:3]) >= b[5+:3]);  end
always_ff @(posedge clk or negedge rn) if (!rn) g1[3:3] = 0; else begin if (((e ? a[2] : a[3]) >>> {{2{1'b1}},e})) g1[3:3] = ((d[10] ^ e) >>> w[57+:2]); if (d[7]) g1[3] = ((e | a[1]) >>> a[0+:3]); end
always_ff @(posedge clk or negedge rn) if (!rn) g1[7:4] = 0; else begin if (((s[7] + a[4]) & 1'd0)) g1[7:4] = {b[3+:3],w[4]}; if (((d[7] | s[2]) + (~&c[2+:2]))) g1[4] = ((~w[38]) | (s[5] ? c[0] : w[30])); end
always @(posedge clk) if ((1'd1 - (b != w[21+:8]))) tb2[0][c[0+:2]] <= 4'(e);
always @(posedge clk) if (c[0]) tb2[1][c[1+:2]] <= g1[0+:4];
always_comb begin st5n = st5; o6 = d[9+:6]; case (st5) T40: begin st5n = 1'd0 ? T41 : T41; o6 = (1'($signed(7'(e)) + $signed(g1[2+:4])) ? (w[68] ? a[2+:6] : {{2{1'b1}},q3}) : 6'(c)); end T41: {o6[5:2],o6[1:0]} = ((&d[2+:2]) ? (s[1] ? b[1+:6] : {{2{1'b0}},q3}) : 6'd9); T42: {o6[5:2],o6[1:0]} = (({{2{1'b0}},c} ^ {{2{1'b0}},q3}) >>> g1[3+:2]); T43: {o6[5:2],o6[1:0]} = ({g1[0],d[1+:5]} * (s[3] ? {{2{1'b0}},c} : w[45+:6])); T44: begin if (((q3[1+:3] >= 3'd0) ^ (g1[1] * g1[6]))) st5n=T44; else if ((3'($signed({{3{1'b1}},q3}) * $signed(c[0+:3])) < (b[5+:3] ^ a[2+:3]))) begin st5n=st5.next(); end o6[4] = ((d[5] - g1[0]) ? (c[2] ? s[6] : q3[3]) : e); end default: st5n = T40; endcase end
always_ff @(posedge clk or negedge rn) if (!rn) st5 <= T40; else st5 <= st5n;
always @(posedge clk or negedge rn) if (!rn) dv7 <= 0; else dv7 <= ~dv7; always @(posedge dv7 or negedge rn) if (!rn) dv7q <= 0; else dv7q <= dv7q + (({{2{1'b0}},o6} << c[0+:2]) * s);
always_comb begin st9n = st9; o10 = (({{2{1'b1}},c} << q3[0+:3]) - (6'(c) ^ b[2+:6])); case (st9) T80: {o10[5:2],o10[1:0]} = (~w[59+:6]); T81: begin if (w[50]) st9n=T81; else if ((1'($signed(s[3+:3]) * $signed(q3[1+:3])) >>> c[2+:2])) begin st9n=st9.next(); end o10[2] = 1'd0; end T82: begin st9n = (e & (12'(g1) >= {{4{1'b0}},dv7q})) ? T81 : T81; o10 = 6'($signed({{3{1'b1}},c}) - $signed(dv7q[4+:3])); end T83: begin st9n = 1'd1 ? T83 : T82; o10 = (~(o6 - g1[1+:6])); end default: st9n = T80; endcase end
always_ff @(posedge clk or negedge rn) if (!rn) st9 <= T80; else st9 <= st9n;
assign out0 = g1;
assign out1 = q3;
assign out2 = o6;
assign out3 = st5;
assign out4 = dv7q;
assign out5 = o10;
assign out6 = st9;
endmodule

//C clk=2@0 rn
module c736000010(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [7:0] out0, output [0:0] out1, output [0:0] out2, output [7:0] out3, output [7:0] out4);
logic [7:0] m1 [8]; logic [3:0] wp2, rp3; wire q4f = (wp2=={~rp3[3],rp3[2:0]}), q4e = wp2==rp3; wire [7:0] q4=m1[rp3[2:0]];
logic [7:0] rf5 [4]; logic [7:0] q6;
logic dv7; logic [7:0] dv7q;
always @(posedge clk) begin if (c[0] && !q4f) begin wp2<=wp2+1'b1; m1[wp2[2:0]] <= (~d[5+:8]); end if (((!w[68+:2]) << 3'(e)) && !q4e) rp3<=rp3+1'b1; end
always @(posedge clk) begin for (int i=0;i<1;i++) if (d[i+4]) rf5[d[13+:2]][8*i+:8] <= ((a[7] | w[40]) ? (b & b) : (d[6+:8] + q4)); q6 <= rf5[(2'd1 | (~w[66+:2]))]; end
always @(posedge clk or negedge rn) if (!rn) dv7 <= 0; else dv7 <= ~dv7 ^ c[1]; always @(posedge dv7 or negedge rn) if (!rn) dv7q <= 0; else dv7q <= dv7q + (~(w[43] ? 8'(e) : q4));
assign out0 = q4;
assign out1 = q4f;
assign out2 = q4e;
assign out3 = q6;
assign out4 = dv7q;
endmodule

//C clk=2@0 rn
module c736000011(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [15:0] out0, output [11:0] out1, output [15:0] out2, output [2:0] out3);
logic [15:0] rf1 [4]; logic [15:0] q2;
function automatic logic [11:0] f3(input logic [11:0] x); logic [11:0] t; t = x; for (int i=0;i<12;i++) begin if (t[0]) break; t = t >> 1; end return t ^ ((x[1+:8] < q2[8+:8]) ? (e ? 12'(c) : x) : ({{4{1'b0}},a} - 12'(s))); endfunction
logic [11:0] o4; assign o4 = f3(12'($countones((s[1+:6] + b[0+:6]))));
logic [15:0] rf5 [8]; logic [15:0] q6;
logic [2:0] p7; logic [0:6] p8;
always @(posedge clk) begin for (int i=0;i<2;i++) if (d[i+4]) rf1[((~s[2+:2]) ^ (w[40] ? w[32+:2] : {{1{1'b0}},e}))][8*i+:8] <= (8'(d[d[0+:3]]) + (s - w[17+:8])); q2 <= rf1[a[6+:2]]; end
always @(posedge clk) begin for (int i=0;i<2;i++) if (d[i+1]) rf5[(s[0+:3] << b[1+:3])][8*i+:8] = ((~q2[3+:8]) + 8'($signed(o4[2+:7]) * $signed({{2{1'b1}},e}))); q6 <= rf5[d[6+:3]]; end
always @(posedge clk) {p7,p8} <= ((10'(c) << q2[10+:3]) * w[31+:10]);
assign out0 = q2;
assign out1 = o4;
assign out2 = q6;
assign out3 = p7;
endmodule

//C clk=2@0 rn
module c736000012(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [7:0] out0, output [7:0] out1, output [7:0] out2, output [7:0] out3, output [31:0] out4);
function automatic logic [7:0] f1(input logic [7:0] x); logic [7:0] t; t = x; for (int i=0;i<8;i++) begin if (t[0]) break; t = t >> 1; end return t ^ x; endfunction
logic [7:0] o2;
function automatic logic [7:0] f3(input logic [7:0] x); f3 = 0; for (int i=0;i<8;i++) if (x[i]) f3 = 8'(i+1); endfunction
logic [7:0] o4; assign o4 = f3((~w[16+:8]));
logic [1:0][3:0] g5;
logic [7:0] tb6 [4][2];
logic [7:0] q7; always_comb begin q7 = 0; for (int i=0;i<4;i++) q7 ^= tb6[i][w[36]]; end
logic [31:0] rf8 [4]; logic [31:0] q9;
always_comb begin o2 = (~(b - a)); if ((1'd1 + (|9'(s)))) o2 = f1(o2); end
for (genvar i=0;i<2;i++) always @(posedge clk) if (d[i]) g5[i] = ((w[49+:4] * s[3+:4]) >>> o2[5+:2]);
always @(posedge clk) if (o4[2]) tb6[0][s[5]] <= b;
always @(posedge clk) if ((1'($signed(b[3+:5]) * $signed(6'(e))) - (e ? c[3] : d[6]))) tb6[1][d[9]] <= b;
always @(negedge clk) if (b[2]) tb6[2][o4[4]] <= (8'($signed(c[0+:3]) >>> $signed(o4[0+:6])) ^ 8'($signed(b[0+:7]) * $signed(w[30+:6])));
always @(posedge clk) if (1'($signed(d[6+:5]) >>> $signed({{5{1'b0}},e}))) tb6[3][o4[7]] <= ((c[3] ? d[4] : c[0]) ? ({{7{1'b0}},e} & s) : (d[6+:8] ^ w[28+:8]));
always @(posedge clk) begin for (int i=0;i<4;i++) if (d[i+5]) rf8[o4[4+:2]][8*i+:8] <= w[34+:8]; q9 <= rf8[((b[4+:2] - q7[1+:2]) + 2'd3)]; end
assign out0 = o2;
assign out1 = o4;
assign out2 = g5;
assign out3 = q7;
assign out4 = q9;
endmodule

//C clk=2@0 rn
module c736000013(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [7:0] out0, output [7:0] out1, output [3:0] out2);
logic [7:0] p1; logic [0:0] p2;
logic dv3; logic [7:0] dv3q;
logic [3:0] tb4 [2][4];
logic [3:0] q5; always_comb begin q5 = 0; for (int i=0;i<2;i++) q5 ^= tb4[i][c[1+:2]]; end
always @(posedge clk) {p1,p2} <= {{5{1'b1}},c};
always @(posedge clk or negedge rn) if (!rn) dv3 <= 0; else dv3 <= ~dv3; always @(posedge dv3 or negedge rn) if (!rn) dv3q <= 0; else dv3q <= dv3q + 8'($signed(a[0+:5]) + $signed(s[1+:6]));
always @(posedge clk) if (p1[4]) tb4[1][a[5+:2]] <= (4'($clog2(b[2+:6])) ^ (d[10+:4] - 4'(e)));
assign out0 = p1;
assign out1 = dv3q;
assign out2 = q5;
endmodule

//C clk=2@0 rn
module c736000014(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [3:0] out0, output [3:0] out1, output [15:0] out2);
logic [3:0] tb1 [2][3];
logic [3:0] q2; always_comb begin q2 = 0; for (int i=0;i<2;i++) q2 ^= tb1[i][w[20+:2]]; end
logic [3:0] g3;
logic [1:0][7:0] rf4 [4]; logic [15:0] q5;
always @(negedge clk) if (((d[12] ? a[4] : a[5]) ^ (s[1] & w[57]))) tb1[0][d[1+:2]] <= 4'($clog2(w[23+:6]));
always @(posedge clk) begin if (((c[2] ^ b[4]) ? (a[3] ? c[1] : s[1]) : q2[2])) g3[0:0] <= ({{11{1'b0}},e} == 12'(q2)); if (d[10]) g3[0] <= ((s[1] ^ d[12]) - (w[34] & b[3])); end
always @(posedge clk) begin if (1'($signed(a[0+:5]) - $signed(w[28+:4]))) g3[3:1] <= q2[0+:3];  end
always @(posedge clk) begin for (int i=0;i<2;i++) if (d[i+0]) rf4[2'($signed(w[42+:7]) - $signed(s[0+:4]))][i] = ((s[6] | q2[3]) ? 8'(c[w[54+:2]]) : 8'(g3[a[2+:2]])); q5 <= rf4[g3[1+:2]]; end
assign out0 = q2;
assign out1 = g3;
assign out2 = q5;
endmodule

//C clk=2@0 rn
module c736000015(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [3:0] out0, output [3:0] out1, output [3:0] out2, output [5:0] out3, output [2:0] out4, output [7:0] out5);
logic [3:0] bx1,by2; logic [3:0] bx1t;
function automatic logic [3:0] f3(input logic [3:0] x); unique casez (x) 4'b1???: f3 = ((x & by2) & x); 4'b0???: f3 = ~x; default: f3 = '1; endcase endfunction
logic [3:0] o4, o4m [3];
typedef enum logic [2:0] {T50=3'd7, T51=3'd5, T52=3'd3, T53=3'd4, T54=3'd2} t5; t5 st6, st6n; logic [5:0] o7;
logic [7:0] g8;
always @(posedge clk) begin bx1t = (a[1+:4] & (a[6] ? {{3{1'b0}},e} : c)); if (a[7]) bx1t = bx1t + bx1;  bx1 <= bx1t; {by2[0],by2[3:1]} <= bx1t ^ 4'($onehot0((6'(c) - d[7+:6]))); end
always_ff @(posedge clk) o4m <= '{f3((4'($onehot(b[0+:6])) | 4'd7)), ((d[3+:4] ^ b[2+:4]) | ({{3{1'b1}},e} | by2)), f3(o4m[0])}; assign o4 = o4m[d[12+:2]];
always_comb begin st6n = st6; o7 = (({{2{1'b0}},c} + {{2{1'b1}},c}) | (w[34] ? 6'(bx1) : 6'(e))); priority case (st6) T50: {o7[5:2],o7[1:0]} = (~(d[5+:6] + a[2+:6])); T51: if ((8'(e) == 8'd1)) st6n = T51; T52: if ((d[3] >>> w[13+:2])) st6n = T54; T53: begin st6n = by2[0] ? T54 : T53; o7 = 6'($onehot((~6'(bx1)))); end T54: {o7[5:2],o7[1:0]} = b[0+:6]; default: st6n = T50; endcase end
always_ff @(posedge clk or negedge rn) if (!rn) st6 <= T50; else st6 <= st6n;
always_ff @(posedge clk or negedge rn) if (!rn) g8[2:0] = 0; else begin if (((8'(e) == {{4{1'b1}},by2}) >> b[2+:3])) g8[2:0] = (3'($signed(s[1+:3]) >>> $signed(w[12+:4])) >> {{2{1'b1}},e}); if (((bx1[2] ? st6[1] : w[9]) ^ (d[0+:3] < w[55+:3]))) g8[0] = ((o4[2] + o7[1]) - ({{4{1'b0}},s} >= 12'(by2))); end
always @(posedge clk) begin if (((b ^ {{7{1'b1}},e}) == {s[4+:4],bx1})) g8[3:3] = ((~&st6[0+:2]) - (~&o4)); if ((1'($signed(o4[1+:3]) - $signed(st6)) ^ (a[0] >>> d[13+:2]))) g8[3] = (&{b[0],8'(bx1)}); end
always_ff @(posedge clk or negedge rn) if (!rn) g8[5:4] = 0; else begin if (((w[56] | c[0]) << bx1[0+:3])) g8[5:4] = 2'd2; if (st6[0]) g8[4] = ((s[3] + a[4]) ^ b[3]); end
always_ff @(posedge clk) if (!rn) g8[7:6] = 0; else begin if ((o7[5] ^ (o7[3] ? o7[1] : bx1[2]))) g8[7:6] = w[69+:2]; if (((by2[2] * e) | o4[2])) g8[6] = o4[1]; end
assign out0 = bx1;
assign out1 = by2;
assign out2 = o4;
assign out3 = o7;
assign out4 = st6;
assign out5 = g8;
endmodule

//C clk=2@0 rn
module c736000016(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [11:0] out0, output [11:0] out1, output [5:0] out2, output [2:0] out3);
function automatic logic [11:0] f1(input logic [11:0] x); if (x[8]) return ({{8{1'b0}},c} * x); f1 = {5'($signed(a[1+:7]) - $signed(a[0+:6])),(x[7] ? x[1+:7] : {{3{1'b1}},c})}; endfunction
logic [11:0] o2;
function automatic logic [11:0] f3(input logic [11:0] x); f3 = 0; for (int i=0;i<12;i++) if (x[i]) f3 = 12'(i+1); endfunction
logic [11:0] o4, o4m [3];
typedef enum logic [2:0] {T50=3'd1, T51=3'd5, T52=3'd4, T53=3'd3} t5; t5 st6, st6n; logic [5:0] o7;
always_comb begin o2 = (~({{8{1'b1}},c} | 12'(e))); if (((s[1] | a[1]) ? (s[4] << d[13+:2]) : (w[4] >>> a[5+:3]))) o2 = f1(o2); end
always_ff @(posedge clk) o4m <= '{f3(((12'(c) & 12'(s)) >>> 2'(e))), 12'(c), f3(o4m[0])}; assign o4 = o4m[c[0+:2]];
always_comb begin st6n = st6; o7 = 6'($signed(5'(c)) + $signed(6'(c))); case (st6) T50: begin if (((a[7] - b[3]) - (!4'(e)))) st6n=T53; else if (1'd0) begin st6n=st6.next(); end o7[2] = ({d[1],d[4+:2]} != 3'd6); end T51: begin if ((~(^o2[5+:2]))) st6n=T53; else if (1'd0) begin st6n=st6.next(); end o7[2] = (1'd1 ^ (!o2[1+:9])); end T52: begin if (({{{2{1'b0}},c},w[8+:2]} < 8'd218)) st6n=T50; else if ((c[2] ^ (o4[5+:3] == c[1+:3]))) begin st6n=st6.next(); end o7[2] = d[0]; end T53: begin if (((d[14] ^ b[5]) & (b[3] + w[14]))) st6n=T53; else if (((w[33+:12] | {{4{1'b1}},a}) >= 12'd1919)) begin st6n=st6.next(); end o7[0] = 1'd0; end default: st6n = T50; endcase end
always_ff @(posedge clk or negedge rn) if (!rn) st6 <= T50; else st6 <= st6n;
assign out0 = o2;
assign out1 = o4;
assign out2 = o7;
assign out3 = st6;
endmodule

//C clk=2@0 rn
module c736000017(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [7:0] out0, output [7:0] out1, output [6:0] out2, output [6:0] out3, output [7:0] out4, output [7:0] out5);
logic [7:0] bx1,by2; logic [7:0] bx1t;
typedef struct packed { logic [3:0] f0; logic [2:0] f1; } t3; t3 sr4, sr4n;
logic [7:0] tb5 [4][2];
logic [7:0] q6; always_comb begin q6 = 0; for (int i=0;i<4;i++) q6 ^= tb5[i][b[3]]; end
logic [7:0] tb7 [2][4];
logic [7:0] q8; always_comb begin q8 = 0; for (int i=0;i<2;i++) q8 ^= tb7[i][sr4n[3+:2]]; end
always @(posedge clk) begin bx1t = (({{4{1'b0}},b} == 12'd3976) ? ({{4{1'b1}},c} | {{4{1'b0}},c}) : ({{4{1'b0}},c} ^ 8'(e))); if (((12'(s) != d[1+:12]) & (w[37+:8] == b))) bx1t = bx1t + bx1;  bx1 <= bx1t; {by2[0],by2[7:1]} <= bx1t ^ 8'(c); end
always_comb begin sr4n = sr4; sr4n.f1 = (~(s[4] ? a[4+:3] : d[4+:3])); sr4n.f1 = (s[4+:3] ^ (~d[7+:3])); sr4n.f0[3] = (by2[6] | ({{4{1'b1}},s} >= 12'd1399)); end
always @(posedge clk) sr4 <= sr4n;
always @(posedge clk) if (((!by2[0+:2]) | (w[13] & c[2]))) tb5[0][c[3]] <= by2;
always @(posedge clk) if (1'($signed(b[1+:7]) >>> $signed(w[0+:4]))) tb5[2][d[13]] <= (~({{1{1'b0}},sr4n} | bx1));
always @(negedge clk) if (s[5]) tb5[3][e] <= {(b[4] ? a[2+:5] : b[0+:5]),sr4[4+:3]};
always @(posedge clk) if (1'($signed(bx1[1+:5]) - $signed(s[2+:4]))) tb7[0][{{1{1'b1}},e}] <= (~8'($signed(sr4) >>> $signed(sr4[0+:6])));
always @(posedge clk) if (((~s[0]) | (d[5] ^ d[11]))) tb7[1][d[5+:2]] <= d[8+:8];
assign out0 = bx1;
assign out1 = by2;
assign out2 = sr4;
assign out3 = sr4n;
assign out4 = q6;
assign out5 = q8;
endmodule

//C clk=2@0 rn
module c736000018(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [3:0] out0, output [7:0] out1, output [0:0] out2, output [0:0] out3, output [3:0] out4, output [3:0] out5);
logic [3:0] tb1 [2][4];
logic [3:0] q2; always_comb begin q2 = 0; for (int i=0;i<2;i++) q2 ^= tb1[i][2'(e)]; end
logic [7:0] m3 [4]; logic [2:0] wp4, rp5; wire q6f = (wp4=={~rp5[2],rp5[1:0]}), q6e = wp4==rp5; wire [7:0] q6=m3[rp5[1:0]];
logic [3:0] g7;
logic [3:0] tb8 [2][3];
logic [3:0] q9; always_comb begin q9 = 0; for (int i=0;i<2;i++) q9 ^= tb8[i][2'(q6f)]; end
always @(posedge clk) if ((3'd6 < 3'd7)) tb1[0][s[1+:2]] <= {b[7],3'($signed(c[0+:3]) >>> $signed(6'(e)))};
always @(posedge clk) if (w[54]) tb1[1][w[30+:2]] <= ((d[11+:4] + c) >> s[5+:3]);
always_ff @(posedge clk) if (!rn) begin wp4<=0; rp5<=0; end else begin if ((!(~q2[1+:2])) && !q6f) begin wp4<=wp4+1'b1; m3[wp4[1:0]] <= ((s & 8'(c)) ^ (b >> b[4+:3])); end if (1'd0 && !q6e) rp5<=rp5+1'b1; end
always @(posedge clk) begin if ((1'($signed(b[0+:3]) * $signed(s[4+:3])) + (q6[1] - c[1]))) g7[0:0] = ((s[1] << {{2{1'b0}},e}) | 1'd1); if ((1'd0 + (d[5] | q6f))) g7[0] = q6f; end
always_ff @(posedge clk or negedge rn) if (!rn) g7[3:1] = 0; else begin if ((({{4{1'b1}},c} * {{4{1'b1}},q2}) >= (b >>> {{1{1'b0}},q6f}))) g7[3:1] = ((a[3+:3] | a[3+:3]) + (~d[4+:3])); if (q6[5]) g7[1] = ((w[16] & q2[0]) ^ (12'(b) < 12'd2966)); end
always @(negedge clk) if (((q6e ? {{2{1'b0}},e} : 3'(e)) != (g7[1+:3] | q6[5+:3]))) tb8[1][q2[0+:2]] <= (~(~4'(q6f)));
assign out0 = q2;
assign out1 = q6;
assign out2 = q6f;
assign out3 = q6e;
assign out4 = g7;
assign out5 = q9;
endmodule

//C clk=2@0 rn
module c736000019(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [15:0] out0, output [0:0] out1, output [5:0] out2, output [2:0] out3, output [7:0] out4);
logic [15:0] rf1 [8]; logic [15:0] q2;
logic [0:0] lq3;
typedef enum logic [2:0] {T40=3'd0, T41=3'd4, T42=3'd5} t4; t4 st5, st5n; logic [5:0] o6;
logic [7:0] tb7 [2][3];
logic [7:0] q8; always_comb begin q8 = 0; for (int i=0;i<2;i++) q8 += tb7[i][{{1{1'b1}},e}]; end
always @(posedge clk) begin for (int i=0;i<2;i++) if (d[i+1]) rf1[{{2{1'b0}},e}][8*i+:8] <= 8'd61; q2 <= rf1[c[0+:3]]; end
always_latch if (1'd1) lq3 = s[7];
always_comb begin st5n = st5; o6 = (({{5{1'b1}},lq3} ^ 6'(lq3)) ^ 6'(c)); case (st5) T40: begin st5n = 1'd0 ? T40 : T42; o6 = 6'd30; end T41: if (d[8]) st5n = T42; T42: {o6[5:2],o6[1:0]} = q2[4+:6]; default: st5n = T40; endcase end
always_ff @(posedge clk or negedge rn) if (!rn) st5 <= T40; else st5 <= st5n;
always @(negedge clk) if ((!(o6[2+:2] | b[4+:2]))) tb7[0][q2[13+:2]] <= ((st5[0] | b[2]) ? (8'(o6) ^ w[53+:8]) : 8'(st5));
assign out0 = q2;
assign out1 = lq3;
assign out2 = o6;
assign out3 = st5;
assign out4 = q8;
endmodule

//C clk=2@0 rn
module c736000020(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [7:0] out0, output [3:0] out1, output [7:0] out2, output [7:0] out3, output [7:0] out4, output [11:0] out5);
logic [7:0] tb1 [2][3];
logic [7:0] q2; always_comb begin q2 = 0; for (int i=0;i<2;i++) q2 ^= tb1[i][2'(e)]; end
function automatic logic [3:0] f3(input logic [3:0] x); unique casez (x) 4'b??0?: f3 = x; 4'b110?: f3 = ~x; default: f3 = '1; endcase endfunction
logic [3:0] o4, o4m [3];
logic [1:0][3:0] g5;
logic [7:0] bx6,by7; logic [7:0] bx6t;
function automatic logic [11:0] f8(input logic [11:0] x); logic [11:0] t; t = x; for (int i=0;i<12;i++) begin if (t[0]) break; t = t >> 1; end return t ^ 12'(g5[q2[6+:2]]); endfunction
logic [11:0] o9; assign o9 = f8(12'(c));
always @(negedge clk) if ((1'd0 + s[3])) tb1[0][c[0+:2]] <= d[0+:8];
always @(posedge clk) if (((b[0] - d[13]) << s[5+:3])) tb1[1][s[4+:2]] <= 8'($signed(d[5+:3]) + $signed(c[0+:3]));
always_ff @(posedge clk) o4m <= '{f3(4'd13), 4'($clog2(s[1+:6])), f3(o4m[0])}; assign o4 = o4m[c[1+:2]];
for (genvar i=0;i<2;i++) always @(posedge clk) if (d[i]) g5[i][a[0+:2]] = s[0];
always @(posedge clk) begin bx6t = 8'd4; if ((~&9'd324)) bx6t = bx6t + bx6;  bx6 <= bx6t; {by7[0],by7[7:1]} <= bx6t ^ 8'($clog2((a[1+:6] >> a[5+:2]))); end
assign out0 = q2;
assign out1 = o4;
assign out2 = g5;
assign out3 = bx6;
assign out4 = by7;
assign out5 = o9;
endmodule

//C clk=2@0 rn
module c736000021(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [11:0] out0, output [15:0] out1, output [5:0] out2, output [2:0] out3, output [15:0] out4, output [3:0] out5);
function automatic logic [11:0] f1(input logic [11:0] x); unique casez (x) 12'b0?0?0?1??11?: f1 = {{4{1'b0}},s}; 12'b?10?1????0?1: f1 = ~x; default: f1 = '1; endcase endfunction
logic [11:0] o2; assign o2 = f1({5'($signed(d[6+:3]) >>> $signed(d[8+:6])),(~w[35+:7])});
logic [1:0][7:0] rf3 [8]; logic [15:0] q4;
typedef enum logic [2:0] {T50=3'd5, T51=3'd1, T52=3'd2, T53=3'd0} t5; t5 st6, st6n; logic [5:0] o7;
logic [15:0] rf8 [4]; logic [15:0] q9;
logic [3:0] tb10 [4][2];
logic [3:0] q11; always_comb begin q11 = 0; for (int i=0;i<4;i++) q11 ^= tb10[i][e]; end
always @(posedge clk) begin for (int i=0;i<2;i++) if (d[i+4]) rf3[((3'(e) << a[2+:3]) * 3'd6)][i] = (~{b[2+:3],o2[6+:5]}); q4 <= rf3[b[2+:3]]; end
always_comb begin st6n = st6; o7 = ((w[18+:6] * {{2{1'b1}},c}) ^ (q4[2+:6] + s[1+:6])); case (st6) T50: begin if ((w[31] & (s[2] ^ s[4]))) st6n=T53; else if (s[6]) begin st6n=st6.next(); end o7[4] = w[16]; end T51: {o7[5:2],o7[1:0]} = w[23+:6]; T52: {o7[5:2],o7[1:0]} = (~o2[1+:6]); T53: if (((~o2[2+:8]) == 8'd87)) st6n = T51; default: st6n = T50; endcase end
always_ff @(posedge clk or negedge rn) if (!rn) st6 <= T50; else st6 <= st6n;
always @(posedge clk) begin for (int i=0;i<2;i++) if (d[i+5]) rf8[(~(a[5] ? d[5+:2] : a[6+:2]))][8*i+:8] = 8'd94; q9 <= rf8[(~(c[1+:2] - w[65+:2]))]; end
always @(negedge clk) if (1'($signed(w[31+:5]) - $signed(o7))) tb10[0][o2[3]] <= ((a[1+:4] - a[0+:4]) ^ (4'(st6) << w[59+:2]));
always @(posedge clk) if (((s[5+:3] >= 3'd4) + ({{4{1'b0}},a} < 12'd2072))) tb10[3][a[4]] <= (~{c[0+:3],q9[8]});
assign out0 = o2;
assign out1 = q4;
assign out2 = o7;
assign out3 = st6;
assign out4 = q9;
assign out5 = q11;
endmodule

//C clk=2@0 rn
module c736000022(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [3:0] out0, output [3:0] out1, output [31:0] out2, output [7:0] out3, output [31:0] out4);
logic [3:0] bx1,by2; logic [3:0] bx1t;
logic [3:0][7:0] g3;
logic dv4; logic [7:0] dv4q;
logic [3:0][7:0] g5;
always @(posedge clk) begin bx1t = 4'($signed(a[1+:5]) + $signed(6'(c))); if (b[4]) bx1t = bx1t + bx1;  bx1 <= bx1t; {by2[0],by2[3:1]} <= bx1t ^ (b[2] ? (d[7+:4] ^ w[65+:4]) : {b[3+:3],e}); end
for (genvar i=0;i<4;i++) always @(posedge clk) if (d[i]) g3[i] = 8'($signed(7'(bx1)) * $signed(d[7+:6]));
always @(posedge clk or negedge rn) if (!rn) dv4 <= 0; else dv4 <= ~dv4; always @(posedge dv4 or negedge rn) if (!rn) dv4q <= 0; else dv4q <= dv4q + ((~s) << g3[10+:2]);
for (genvar i=0;i<4;i++) always @(posedge clk) if (d[i]) g5[i][a[3+:3]] = w[62];
assign out0 = bx1;
assign out1 = by2;
assign out2 = g3;
assign out3 = dv4q;
assign out4 = g5;
endmodule

//C clk=2@0 rn
module c736000023(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [16:0] out0, output [16:0] out1, output [11:0] out2, output [7:0] out3, output [7:0] out4, output [15:0] out5);
typedef struct packed { logic [7:0] f0; logic [2:0] f1; logic [2:0] f2; logic [2:0] f3; } t1; t1 sr2, sr2n;
function automatic logic [11:0] f3(input logic [11:0] x); logic [11:0] t; t = x; for (int i=0;i<12;i++) begin if (t[0]) break; t = t >> 1; end return t ^ 12'($signed(w[13+:5]) >>> $signed(b[1+:4])); endfunction
logic [11:0] o4;
logic dv5; logic [7:0] dv5q;
logic dv6; logic [7:0] dv6q;
logic [3:0][3:0] g7;
always_comb begin sr2n = sr2; sr2n.f3 = ((b[2+:3] ^ c[0+:3]) | (a[2+:3] & a[0+:3])); sr2n.f3 = (~(s[2+:3] * a[0+:3])); sr2n.f1 = (~(s[0+:3] ^ c[0+:3])); end
always_ff @(posedge clk) if (!rn) sr2 <= '{default:'1}; else sr2 <= sr2n;
always @(posedge clk) o4 <= f3(sr2[0+:12]) ^ f3(12'($signed(5'(c)) >>> $signed(sr2[1+:3])));
always @(posedge clk or negedge rn) if (!rn) dv5 <= 0; else dv5 <= ~dv5; always @(posedge dv5 or negedge rn) if (!rn) dv5q <= 0; else dv5q <= dv5q + ((sr2n[11] ? b : a) + sr2n[5+:8]);
always @(posedge clk or negedge rn) if (!rn) dv6 <= 0; else dv6 <= ~dv6 ^ d[2]; always @(posedge dv6 or negedge rn) if (!rn) dv6q <= 0; else dv6q <= dv6q + ((w[27+:8] << c[0+:3]) & 8'd177);
for (genvar i=0;i<4;i++) always @(posedge clk) if (d[i]) g7[i] = 4'd3;
assign out0 = sr2;
assign out1 = sr2n;
assign out2 = o4;
assign out3 = dv5q;
assign out4 = dv6q;
assign out5 = g7;
endmodule

//C clk=2@0 rn
module c736000024(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [11:0] out0, output [0:0] out1, output [7:0] out2, output [7:0] out3, output [0:0] out4);
function automatic logic [11:0] f1(input logic [11:0] x); f1 = 12'd6; for (int i=11;i>=0;i--) begin if (!x[i]) continue; f1 = f1 + 12'(i); if (f1[0]) return x; end endfunction
logic [11:0] o2; assign o2 = f1(((12'(c) ^ d[4+:12]) | (~12'(s))));
logic [0:0] lq3;
logic dv4; logic [7:0] dv4q;
logic [7:0] tb5 [4][2];
logic [7:0] q6; always_comb begin q6 = 0; for (int i=0;i<4;i++) q6 |= tb5[i][o2[0]]; end
logic [0:0] lq7;
always_latch if ((1'd0 ? c[3] : (s[5] ^ e))) lq3 = e;
always @(posedge clk or negedge rn) if (!rn) dv4 <= 0; else dv4 <= ~dv4; always @(posedge dv4 or negedge rn) if (!rn) dv4q <= 0; else dv4q <= dv4q + 8'(lq3);
always @(negedge clk) if (1'd0) tb5[0][d[10]] <= a;
always @(posedge clk) if (w[34]) tb5[1][b[7]] <= (8'd48 | (o2[4+:8] | 8'(e)));
always @(negedge clk) if (1'd0) tb5[2][w[10]] <= (({{7{1'b1}},lq3} ^ 8'(lq3)) & (e ? a : {{7{1'b0}},e}));
always @(posedge clk) if (1'($signed(s[0+:7]) * $signed(d[11+:3]))) tb5[3][e] <= ((o2[2+:8] ^ o2[2+:8]) ^ (d[4+:8] | d[3+:8]));
always_latch if (!clk) lq7 = (e - a[7]);
assign out0 = o2;
assign out1 = lq3;
assign out2 = dv4q;
assign out3 = q6;
assign out4 = lq7;
endmodule

//C clk=2@0 rn
module c736000025(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [11:0] out0, output [4:0] out1, output [3:0] out2, output [3:0] out3, output [3:0] out4);
function automatic logic [11:0] f1(input logic [11:0] x); int j; j = 0; while (j < 12) begin f1[j] = x[11-j]; j++; end endfunction
logic [11:0] o2;
logic [4:0] p3; logic [0:0] p4;
logic [3:0] bx5,by6; logic [3:0] bx5t;
logic [3:0] tb7 [2][4];
logic [3:0] q8; always_comb begin q8 = 0; for (int i=0;i<2;i++) q8 += tb7[i][b[1+:2]]; end
always @(posedge clk) o2 <= f1((~12'd2841)) ^ f1(((d[4+:12] << d[9+:3]) | (w[23+:12] * d[0+:12])));
always @(posedge clk) {p3,p4} <= {<<{a[1+:6]}};
always @(posedge clk) begin bx5t = ((w[33+:4] | o2[8+:4]) * (a[4+:4] + o2[7+:4])); if (((|c[1+:2]) ? a[3] : 1'($signed({{3{1'b1}},c}) + $signed(6'(e))))) bx5t = bx5t + bx5; bx5t[3] = (1'($signed(s[1+:7]) + $signed(s[3+:3])) - (p3[2] ? o2[9] : s[2])); bx5 <= bx5t; {by6[0],by6[3:1]} <= bx5t ^ 4'd10; end
always @(negedge clk) if (((b[2] | b[7]) ^ (by6[3] | c[3]))) tb7[0][bx5[2+:2]] <= ({e,w[36+:3]} * ({{3{1'b0}},e} << bx5[0+:3]));
always @(posedge clk) if (1'd1) tb7[1][{{1{1'b0}},e}] <= (~(~by6));
assign out0 = o2;
assign out1 = p3;
assign out2 = bx5;
assign out3 = by6;
assign out4 = q8;
endmodule

//C clk=2@0 rn
module c736000026(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [31:0] out0, output [3:0] out1);
logic [31:0] g1;
logic [3:0] tb2 [4][2];
logic [3:0] q3; always_comb begin q3 = 0; for (int i=0;i<4;i++) q3 ^= tb2[i][w[7]]; end
always @(posedge clk) begin if ((({{2{1'b0}},e} >= w[5+:3]) & (a[5] + s[6]))) g1[3:0] <= s[0+:4];  end
always @(posedge clk) begin if ((1'($signed(w[43+:5]) >>> $signed(w[33+:3])) ^ 1'($signed(b[2+:3]) * $signed(w[44+:6])))) g1[6:4] <= (3'd7 & (d[3+:3] >>> {{1{1'b1}},e}));  end
always @(posedge clk) begin if (1'd1) g1[11:7] <= ((~s[3+:5]) ^ 5'($signed(w[18+:3]) + $signed(a[4+:3]))); if (({s[5+:2],c[3]} != 3'd1)) g1[7] <= e; end
always_ff @(posedge clk) if (!rn) g1[31:12] <= 0; else begin if ((!(9'(b) - {{1{1'b0}},a}))) g1[31:12] <= (b[6] ? (20'(c) ^ w[1+:20]) : (w[19+:20] - w[23+:20]));  end
always @(posedge clk) if (w[25]) tb2[1][g1[21]] <= ((g1[19+:4] + b[3+:4]) & (~b[3+:4]));
always @(negedge clk) if ((b[6] ? (a < d[5+:8]) : 1'd1)) tb2[2][c[0]] <= 4'($countones(6'($clog2(a[1+:6]))));
always @(posedge clk) if (a[1]) tb2[3][b[3]] <= ((~w[42+:4]) ^ (a[6] ? a[3+:4] : d[10+:4]));
assign out0 = g1;
assign out1 = q3;
endmodule

//C clk=2@0 rn
module c736000027(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [31:0] out0, output [16:0] out1, output [16:0] out2, output [7:0] out3);
logic [3:0][7:0] rf1 [4]; logic [31:0] q2;
typedef struct packed { logic [3:0] f0; logic [3:0] f1; logic [0:0] f2; logic [7:0] f3; } t3; t3 sr4, sr4n;
logic dv5; logic [7:0] dv5q;
always @(posedge clk) begin for (int i=0;i<4;i++) if (d[i+1]) rf1[2'($signed({{2{1'b0}},e}) - $signed({{3{1'b1}},e}))][i] <= w[39+:8]; q2 <= rf1[(~(a[5+:2] + s[0+:2]))]; end
always_comb begin sr4n = sr4; if ((b[6] ? (w[66] + q2[13]) : (b[1] * c[1]))) sr4n = '{default:'0}; if (((w[41+:12] - {{4{1'b0}},b}) != 12'd3176)) sr4n.f2 = (~&({{5{1'b1}},c} ^ {{1{1'b1}},a})); sr4n.f1 = 4'd12; end
always @(posedge clk) sr4 <= sr4n;
always @(posedge clk or negedge rn) if (!rn) dv5 <= 0; else dv5 <= ~dv5 ^ q2[9]; always @(posedge dv5 or negedge rn) if (!rn) dv5q <= 0; else dv5q <= dv5q + {{7{1'b0}},e};
assign out0 = q2;
assign out1 = sr4;
assign out2 = sr4n;
assign out3 = dv5q;
endmodule

//C clk=2@0 rn
module c736000028(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [7:0] out0, output [7:0] out1, output [17:0] out2, output [17:0] out3, output [3:0] out4);
logic [7:0] rf1 [4]; logic [7:0] q2;
logic [7:0] rf3 [8]; logic [7:0] q4;
typedef struct packed { logic [0:0] f0; logic [7:0] f1; logic [7:0] f2; logic [0:0] f3; } t5; t5 sr6, sr6n;
function automatic logic [3:0] f7(input logic [3:0] x); f7 = 4'd0; for (int i=3;i>=0;i--) begin if (!x[i]) continue; f7 = f7 + 4'(i); if (f7[0]) return x; end endfunction
logic [3:0] o8;
for (genvar i=0;i<1;i++) always @(posedge clk) if (d[5]) rf1[((b[6+:2] ^ s[1+:2]) ^ 2'(w[b[1+:3]]))][8*i+:8] <= w[64+:8];
assign q2 = rf1[b[6+:2]];
always @(posedge clk) begin for (int i=0;i<1;i++) if (d[i+2]) rf3[((s[4+:3] & q2[2+:3]) | w[69+:3])][8*i+:8] <= (~8'($signed(w[27+:5]) >>> $signed(q2[0+:6]))); q4 <= rf3[a[1+:3]]; end
always_comb begin sr6n = sr6; if (((a[1] ^ d[13]) ? (d[6] | q2[2]) : 1'($signed(d[5+:5]) * $signed(3'(e))))) sr6n.f2 = {(s[5] ? q2[3+:3] : b[2+:3]),5'($countones(q2[0+:6]))}; sr6n.f3[0] = (c[0] - (w[59] ? w[62] : b[0])); if (({d[11+:2],w[4+:10]} < 12'd1863)) sr6n.f3 = 1'd1; end
always @(posedge clk) sr6 <= sr6n;
always @(posedge clk) o8 <= f7(((e - a[5]) ? (sr6n[14+:4] & sr6n[13+:4]) : 4'(b[s[5+:2]]))) ^ f7((1'($signed({{4{1'b0}},e}) - $signed(sr6n[0+:6])) ? sr6[7+:4] : (~4'(e))));
assign out0 = q2;
assign out1 = q4;
assign out2 = sr6;
assign out3 = sr6n;
assign out4 = o8;
endmodule

//C clk=2@0 rn
module c736000029(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [31:0] out0, output [7:0] out1, output [7:0] out2, output [7:0] out3, output [2:0] out4);
logic [31:0] rf1 [4]; logic [31:0] q2;
logic [7:0] lq3;
logic dv4; logic [7:0] dv4q;
logic [7:0] rf5 [4]; logic [7:0] q6;
logic [2:0] p7; logic [0:0] p8;
always @(posedge clk) begin for (int i=0;i<4;i++) if (d[i+6]) rf1[2'd3][8*i+:8] <= 8'($clog2((b[0+:6] - w[31+:6]))); q2 <= rf1[((a[5+:2] * a[5+:2]) - d[5+:2])]; end
always_latch if (clk) lq3 = ((b[7] ? w[26+:8] : q2[23+:8]) | d[7+:8]);
always @(posedge clk or negedge rn) if (!rn) dv4 <= 0; else dv4 <= ~dv4 ^ w[48]; always @(posedge dv4 or negedge rn) if (!rn) dv4q <= 0; else dv4q <= dv4q + (~(q2[2+:8] >>> a[5+:2]));
always @(posedge clk) begin for (int i=0;i<1;i++) if (d[i+2]) rf5[((s[6+:2] + dv4q[2+:2]) ^ (s[3+:2] * {{1{1'b1}},e}))][8*i+:8] <= (~8'd193); q6 <= rf5[((lq3[2+:2] | c[0+:2]) << q2[7+:3])]; end
always_comb {p7,p8} = {<<{w[61+:4]}};
assign out0 = q2;
assign out1 = lq3;
assign out2 = dv4q;
assign out3 = q6;
assign out4 = p7;
endmodule

//C clk=2@0 rn
module c736000031(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [3:0] out0, output [7:0] out1, output [3:0] out2, output [3:0] out3);
logic [3:0] lq1;
logic [7:0] g2;
logic [3:0] bx3,by4; logic [3:0] bx3t;
always_latch if (!clk) lq1 = (~c);
always_ff @(posedge clk or negedge rn) if (!rn) g2[0+:2] = 0; else if (1'd1) g2[1-1'(1'(~1'($signed({{3{1'b1}},c}) - $signed(lq1[1+:3]))))] = 1'd1 ^ g2[0];
always @(negedge clk) if ((~1'($signed(a[0+:7]) * $signed(s[2+:6])))) g2[3-1'(1'd0)] = lq1[0] ^ g2[2];
always_ff @(posedge clk or negedge rn) if (!rn) g2[4+:2] = 2; else if (1'd0) g2[5-1'(1'(~|(s[0+:4] ^ a[1+:4])))] = (1'd0 & 1'd1);
always @(posedge clk) if (((s[4] | b[5]) + (b[3] ? e : d[13]))) g2[7-1'(1'(1'($signed(a[3+:5]) - $signed({{5{1'b1}},e})) >> s[3+:3]))] = w[19];
always @(posedge clk) begin bx3t = ((~s[4+:4]) ^ b[3+:4]); if (1'($signed(s[0+:7]) - $signed({{3{1'b1}},e}))) bx3t = bx3t + bx3;  bx3 <= bx3t; {by4[0],by4[3:1]} <= bx3t ^ ((b[0+:4] + a[2+:4]) * (s[1] ? {{3{1'b0}},e} : b[1+:4])); end
assign out0 = lq1;
assign out1 = g2;
assign out2 = bx3;
assign out3 = by4;
endmodule

//C clk=2@0 rn
module c736000032(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [7:0] out0, output [0:0] out1, output [0:0] out2, output [5:0] out3, output [2:0] out4);
logic [7:0] m1 [4]; logic [2:0] wp2, rp3; wire q4f = (wp2=={~rp3[2],rp3[1:0]}), q4e = wp2==rp3; wire [7:0] q4=m1[rp3[1:0]];
typedef enum logic [2:0] {T50=3'd4, T51=3'd7, T52=3'd6} t5; t5 st6, st6n; logic [5:0] o7;
always @(posedge clk) begin if (((b[6] ^ c[2]) ^ (c[3] ? w[44] : e)) && !q4f) begin wp2<=wp2+1'b1; m1[wp2[1:0]] <= (~(s ^ d[0+:8])); end if (e && !q4e) rp3<=rp3+1'b1; end
always_comb begin st6n = st6; o7 = (6'd34 + {{5{1'b1}},e}); case (st6) T50: {o7[5:2],o7[1:0]} = ((~w[37+:6]) >>> 2'(q4f)); T51: if ((d[9+:3] != b[2+:3])) st6n = T51; T52: {o7[5:2],o7[1:0]} = {5'(q4e),q4f}; default: st6n = T50; endcase end
always_ff @(posedge clk or negedge rn) if (!rn) st6 <= T50; else st6 <= st6n;
assign out0 = q4;
assign out1 = q4f;
assign out2 = q4e;
assign out3 = o7;
assign out4 = st6;
endmodule

//C clk=2@0 rn
module c736000033(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [7:0] out0, output [3:0] out1, output [5:0] out2, output [5:0] out3, output [0:0] out4);
function automatic logic [7:0] f1(input logic [7:0] x); logic [7:0] t; t = x; for (int i=0;i<8;i++) begin if (t[0]) break; t = t >> 1; end return t ^ 8'($onehot((~{{5{1'b1}},e}))); endfunction
logic [7:0] o2;
logic [3:0] lq3;
typedef struct packed { logic [0:0] f0; logic [0:0] f1; logic [2:0] f2; logic [0:0] f3; } t4; t4 sr5, sr5n;
logic [0:0] lq6;
always_comb begin o2 = 8'($onehot0(6'd10)); if (b[6]) o2 = f1(o2); end
always_latch if (clk) lq3 = ((~a[4+:4]) + (s[2+:4] | c));
always_comb begin sr5n = sr5; sr5n.f2[2] = 1'($signed(b[2+:5]) + $signed(b[2+:4])); if (((b[0] ^ e) + (a[5] ^ s[2]))) sr5n.f2 = ((o2[1+:3] >> b[1+:3]) - 3'd3); sr5n.f3 = (({{4{1'b0}},a} == {{4{1'b0}},b}) + c[1]); end
always_ff @(posedge clk) if (!rn) sr5 <= '{default:'1}; else sr5 <= sr5n;
always_latch if (clk) lq6 = ((~8'(sr5n)) >= 8'(c));
assign out0 = o2;
assign out1 = lq3;
assign out2 = sr5;
assign out3 = sr5n;
assign out4 = lq6;
endmodule

//C clk=2@0 rn
module c736000034(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [4:0] out0, output [15:0] out1, output [0:0] out2, output [0:0] out3);
logic [4:0] p1; logic [0:0] p2;
logic [15:0] m3 [8]; logic [3:0] wp4, rp5; wire q6f = (wp4=={~rp5[3],rp5[2:0]}), q6e = wp4==rp5; wire [15:0] q6=m3[rp5[2:0]];
always_comb {p1,p2} = (~6'(d[c[1+:3]]));
always @(posedge clk) begin if ((a[7] ^ (p1[3] * a[1])) && !q6f) begin wp4<=wp4+1'b1; m3[wp4[2:0]] <= {{8{1'b0}},s}; end if ((|9'(d[a[1+:3]])) && !q6e) rp5<=rp5+1'b1; end
assign out0 = p1;
assign out1 = q6;
assign out2 = q6f;
assign out3 = q6e;
endmodule

//C clk=2@0 rn
module c736000035(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [31:0] out0, output [3:0] out1, output [3:0] out2, output [7:0] out3);
logic [31:0] g1;
logic [3:0] bx2,by3; logic [3:0] bx2t;
logic dv4; logic [7:0] dv4q;
always @(posedge clk) if (d[2]) g1[7-3'(3'(b[5+:3] ^ {2'(e),s[5]}))] <= w[51] ^ g1[0];
always @(posedge clk) if (c[1]) g1[15-3'(3'((~3'(e)) | 3'($signed(s[3+:5]) >>> $signed(s[0+:4]))))] <= ((s[2] + s[1]) ? (c[2] ? s[6] : s[7]) : (12'(a) < {{4{1'b0}},a}));
always @(negedge clk) if (((b[6] * w[58]) >>> c[0+:2])) g1[23-3'(3'(c[0+:3] + (~s[4+:3])))] <= 1'($signed(w[1+:5]) * $signed({{3{1'b0}},e})) ^ g1[16];
always_ff @(posedge clk or negedge rn) if (!rn) g1[24+:8] <= 112; else if ((({{7{1'b0}},e} < w[27+:8]) ^ (c[3] & a[6]))) g1[31-3'(3'(~(~d[9+:3])))] <= s[5];
always @(posedge clk) begin bx2t = (b[0+:4] - 4'(e)); if (1'($signed(d[0+:7]) - $signed(a[2+:6]))) bx2t = bx2t + bx2;  bx2 <= bx2t; {by3[0],by3[3:1]} <= bx2t ^ {(b[7] ? a[4] : w[39]),(a[4+:3] + d[8+:3])}; end
always @(posedge clk or negedge rn) if (!rn) dv4 <= 0; else dv4 <= ~dv4; always @(posedge dv4 or negedge rn) if (!rn) dv4q <= 0; else dv4q <= dv4q + ((~8'(c)) * {{7{1'b0}},e});
assign out0 = g1;
assign out1 = bx2;
assign out2 = by3;
assign out3 = dv4q;
endmodule

//C clk=2@0 rn
module c736000036(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [3:0] out0, output [3:0] out1, output [7:0] out2, output [7:0] out3, output [3:0] out4, output [3:0] out5, output [3:0] out6);
logic [3:0] bx1,by2; logic [3:0] bx1t;
logic dv3; logic [7:0] dv3q;
logic [7:0] tb4 [2][4];
logic [7:0] q5; always_comb begin q5 = 0; for (int i=0;i<2;i++) q5 ^= tb4[i][2'(e)]; end
function automatic logic [3:0] f6(input logic [3:0] x); f6 = 0; for (int i=0;i<4;i++) if (x[i]) f6 = 4'(i+1); endfunction
logic [3:0] o7; assign o7 = f6(((~by2) & 4'd8));
logic [3:0] bx8,by9; logic [3:0] bx8t;
always @(posedge clk) begin bx1t = (~(~a[3+:4])); if (((s[5] + e) * (c[2] >> c[0+:3]))) bx1t = bx1t + bx1;  bx1 <= bx1t; {by2[0],by2[3:1]} <= bx1t ^ 4'd15; end
always @(posedge clk or negedge rn) if (!rn) dv3 <= 0; else dv3 <= ~dv3 ^ s[2]; always @(posedge dv3 or negedge rn) if (!rn) dv3q <= 0; else dv3q <= dv3q + {{7{1'b1}},e};
always @(posedge clk) if ((a[6] >>> s[1+:3])) tb4[0][d[6+:2]] <= s;
always @(posedge clk) begin bx8t = 4'($countones((~{{5{1'b1}},e}))); if (1'd0) bx8t = bx8t + bx8;  bx8 <= bx8t; {by9[0],by9[3:1]} <= bx8t ^ (bx1 ^ b[3+:4]); end
assign out0 = bx1;
assign out1 = by2;
assign out2 = dv3q;
assign out3 = q5;
assign out4 = o7;
assign out5 = bx8;
assign out6 = by9;
endmodule

//C clk=2@0 rn
module c736000037(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [7:0] out0, output [15:0] out1, output [7:0] out2, output [0:0] out3, output [0:0] out4, output [11:0] out5);
logic [7:0] rf1 [4]; logic [7:0] q2;
logic [1:0][7:0] rf3 [4]; logic [15:0] q4;
logic [7:0] m5 [2]; logic [1:0] wp6, rp7; wire q8f = (wp6=={~rp7[1],rp7[0:0]}), q8e = wp6==rp7; wire [7:0] q8=m5[rp7[0:0]];
function automatic logic [11:0] f9(input logic [11:0] x); unique casez (x) 12'b1????00??1??: f9 = ((q4[3+:12] << b[2+:2]) * {x[4+:8],4'(q8e)}); 12'b?1???1???0?0: f9 = ~x; default: f9 = '1; endcase endfunction
logic [11:0] o10;
always @(posedge clk) begin for (int i=0;i<1;i++) if (d[i+3]) rf1[(2'(a[2'(e)]) - 2'd3)][8*i+:8] <= ({{4{1'b0}},c} ^ (w[67] ? b : w[47+:8])); q2 <= rf1[c[2+:2]]; end
always @(posedge clk) begin for (int i=0;i<2;i++) if (d[i+5]) rf3[s[3+:2]][i] <= (~b); q4 <= rf3[(~(q2[4+:2] ^ w[14+:2]))]; end
always_ff @(posedge clk or negedge rn) if (!rn) begin wp6<=0; rp7<=0; end else begin if (((a[0+:3] & d[7+:3]) >= (~a[4+:3])) && !q8f) begin wp6<=wp6+1'b1; m5[wp6[0:0]] <= (~{a[0+:5],q4[6+:3]}); end if (1'd0 && !q8e) rp7<=rp7+1'b1; end
always_comb begin o10 = (1'd0 ? 12'(c[d[5+:2]]) : {{11{1'b0}},e}); if (1'd1) o10 = f9(o10); end
assign out0 = q2;
assign out1 = q4;
assign out2 = q8;
assign out3 = q8f;
assign out4 = q8e;
assign out5 = o10;
endmodule

//C clk=2@0 rn
module c736000039(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [15:0] out0, output [11:0] out1, output [3:0] out2);
logic [15:0] g1;
function automatic logic [11:0] f2(input logic [11:0] x); f2 = 0; for (int i=0;i<12;i++) if (x[i]) f2 = 12'(i+1); endfunction
logic [11:0] o3, o3m [3];
logic [1:0][1:0] g4;
always @(posedge clk) begin if (((w[62] >> a[3+:2]) + (s[0] * e))) g1[7:0] = (d[3+:8] - 8'($signed(c[0+:3]) * $signed({{2{1'b0}},c})));  end
always @(negedge clk) begin if (a[6]) g1[10:8] = 3'd4;  end
always_ff @(posedge clk) if (!rn) g1[14:11] = 0; else begin if (s[6]) g1[14:11] = (~c);  end
always_ff @(posedge clk or negedge rn) if (!rn) g1[15:15] = 0; else begin if ((s[4] - (d[14] ^ a[7]))) g1[15:15] = (b[7] ? (c[2] >>> s[3+:2]) : 1'd0);  end
always_ff @(posedge clk) o3m <= '{f2(12'(c)), (({{8{1'b1}},c} & d[4+:12]) | ({{4{1'b1}},s} * 12'(c))), f2(o3m[0])}; assign o3 = o3m[b[1+:2]];
for (genvar i=0;i<2;i++) always @(posedge clk) if (d[i]) g4[i][a[2]] = ((s[7] ^ g1[0]) ^ (s >= 8'd185));
assign out0 = g1;
assign out1 = o3;
assign out2 = g4;
endmodule

//C clk=2@0 rn
module c736000040(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [4:0] out0, output [15:0] out1);
logic [4:0] p1; logic [0:3] p2;
logic [1:0][7:0] rf3 [8]; logic [15:0] q4;
always @(posedge clk) {p1,p2} <= ((9'(e) >>> a[4+:2]) | ({{1{1'b1}},a} | {{5{1'b1}},c}));
always @(posedge clk) begin for (int i=0;i<2;i++) if (d[i+7]) rf3[3'($signed(c[0+:3]) >>> $signed(s[2+:3]))][i] = {a[2+:4],({{3{1'b0}},e} * s[2+:4])}; q4 <= rf3[(1'd0 ? p1[2+:3] : (b[4+:3] | w[24+:3]))]; end
assign out0 = p1;
assign out1 = q4;
endmodule

//C clk=2@0 rn
module c736000041(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [7:0] out0, output [11:0] out1);
function automatic logic [7:0] f1(input logic [7:0] x); logic [7:0] t; t = x; for (int i=0;i<8;i++) begin if (t[0]) break; t = t >> 1; end return t ^ (8'($signed(w[52+:7]) >>> $signed(a[1+:6])) >>> {{2{1'b1}},e}); endfunction
logic [7:0] o2, o2m [3];
function automatic logic [11:0] f3(input logic [11:0] x); logic [11:0] t; t = x; for (int i=0;i<12;i++) begin if (t[0]) break; t = t >> 1; end return t ^ x; endfunction
logic [11:0] o4; assign o4 = f3((12'($onehot(b[2+:6])) + 12'($clog2({{2{1'b0}},c}))));
always_ff @(posedge clk) o2m <= '{f1((~(8'(e) - w[37+:8]))), 8'($signed(3'(e)) * $signed(c)), f1(o2m[0])}; assign o2 = o2m[w[66+:2]];
assign out0 = o2;
assign out1 = o4;
endmodule

//C clk=2@0 rn
module c736000043(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [4:0] out0, output [7:0] out1);
logic [4:0] p1; logic [0:0] p2;
logic dv3; logic [7:0] dv3q;
always_comb {p1,p2} = {<<{w[45+:6]}};
always @(posedge clk or negedge rn) if (!rn) dv3 <= 0; else dv3 <= ~dv3 ^ w[45]; always @(posedge dv3 or negedge rn) if (!rn) dv3q <= 0; else dv3q <= dv3q + {{4{1'b1}},c};
assign out0 = p1;
assign out1 = dv3q;
endmodule

//C clk=2@0 rn
module c736000044(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [7:0] out0, output [7:0] out1);
logic [7:0] g1;
logic [7:0] rf2 [8]; logic [7:0] q3;
always @(posedge clk) if ((~e)) g1[0+2'(2'(a[0+:2] - (~d[8+:2])))] = ((a[3] >> a[2+:2]) | (s[6] ^ s[5])) ^ g1[0];
always_ff @(posedge clk or negedge rn) if (!rn) g1[4+:4] = 2; else if (((e & e) - (a[3+:3] >= 3'd7))) g1[4+2'(c[1+:2])] = ((~d[13]) ^ c[0]);
always @(posedge clk) begin for (int i=0;i<1;i++) if (d[i+1]) rf2[((w[13+:12] != 12'd1483) ? (s[7] ? c[0+:3] : w[13+:3]) : (b[2] ? w[34+:3] : {{2{1'b0}},e}))][8*i+:8] <= ((a - s) & (s ^ s)); q3 <= rf2[3'($signed(s[2+:3]) * $signed(a[4+:4]))]; end
assign out0 = g1;
assign out1 = q3;
endmodule

//C clk=2@0 rn
module c736000045(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [3:0] out0, output [3:0] out1, output [15:0] out2, output [3:0] out3, output [12:0] out4, output [12:0] out5);
logic [3:0] bx1,by2; logic [3:0] bx1t;
logic [15:0] g3;
logic [3:0] tb4 [2][4];
logic [3:0] q5; always_comb begin q5 = 0; for (int i=0;i<2;i++) q5 |= tb4[i][b[3+:2]]; end
typedef struct packed { logic [2:0] f0; logic [2:0] f1; logic [3:0] f2; logic [2:0] f3; } t6; t6 sr7, sr7n;
always @(posedge clk) begin bx1t = ((4'(e) ^ b[3+:4]) ^ (s[1+:4] - w[42+:4])); if (((e ^ e) | (e | b[4]))) bx1t = bx1t + bx1; bx1t[2] = (d[8] ? (s[5] << d[6+:3]) : (w[41+:12] >= 12'd376)); bx1 <= bx1t; {by2[0],by2[3:1]} <= bx1t ^ b[3+:4]; end
always_ff @(posedge clk or negedge rn) if (!rn) g3[6:0] <= 0; else begin if ((1'($signed(w[41+:3]) >>> $signed(by2)) ? 1'd1 : ({{7{1'b0}},e} == 8'd109))) g3[6:0] <= 7'($signed(w[46+:7]) - $signed(by2)); if (((by2[0] ^ b[0]) ^ (d[5] ? d[2] : d[4]))) g3[0] <= ((by2[2] >>> c[1+:3]) ? (~w[51]) : (s[3] ^ d[12])); end
always @(posedge clk) begin if ((|4'($onehot(b[0+:6])))) g3[15:7] <= d[1+:9]; if ((1'd0 ^ (w[60+:8] != {{4{1'b0}},by2}))) g3[7] <= ((by2[1] * b[7]) & (a[4] ^ bx1[2])); end
always @(posedge clk) if (g3[13]) tb4[0][w[8+:2]] <= ((s[2] ? bx1 : c) | by2);
always @(negedge clk) if (((s[3] ? w[11] : e) ^ g3[11])) tb4[1][b[1+:2]] <= 4'd7;
always_comb begin sr7n = sr7; if (1'd1) sr7n.f3 = ((g3[4+:3] ^ a[4+:3]) + 3'd5); if (1'($signed(w[53+:7]) >>> $signed(bx1))) sr7n.f1 = 3'($signed(s[0+:7]) + $signed(w[69+:3])); if (((~b[1]) * d[5])) sr7n = '{default:'0}; end
always @(posedge clk) sr7 <= sr7n;
assign out0 = bx1;
assign out1 = by2;
assign out2 = g3;
assign out3 = q5;
assign out4 = sr7;
assign out5 = sr7n;
endmodule

//C clk=2@0 rn
module c736000046(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [15:0] out0, output [7:0] out1, output [0:0] out2, output [0:0] out3, output [3:0] out4, output [4:0] out5, output [0:0] out6, output [0:0] out7, output [7:0] out8);
logic [15:0] g1;
logic [7:0] m2 [4]; logic [2:0] wp3, rp4; wire q5f = (wp3=={~rp4[2],rp4[1:0]}), q5e = wp3==rp4; wire [7:0] q5=m2[rp4[1:0]];
logic [3:0] tb6 [2][4];
logic [3:0] q7; always_comb begin q7 = 0; for (int i=0;i<2;i++) q7 |= tb6[i][2'(q5e)]; end
logic [4:0] m8 [8]; logic [3:0] wp9, rp10; wire q11f = (wp9=={~rp10[3],rp10[2:0]}), q11e = wp9==rp10; wire [4:0] q11=m8[rp10[2:0]];
logic [3:0][1:0] g12;
always @(posedge clk) if (((a[0+:3] == 3'd3) ^ (!w[44+:9]))) g1[7-3'(3'(b[5+:3] | a[3+:3]))] = 1'd0;
always @(posedge clk) if ((|{s[4],w[13]})) g1[15-3'(3'(b[s[1+:2]]))] = 1'($signed(d[2+:5]) * $signed(d[1+:4]));
always_ff @(posedge clk or negedge rn) if (!rn) begin wp3<=0; rp4<=0; end else begin if ((~(e ? s[7] : c[0])) && !q5f) begin wp3<=wp3+1'b1; m2[wp3[1:0]] <= 8'd103; end if ((~(e ^ g1[1])) && !q5e) rp4<=rp4+1'b1; end
always @(posedge clk) if (((^9'(q5e)) | (c[2] >>> w[49+:2]))) tb6[1][d[14+:2]] <= (({{3{1'b0}},q5e} & b[4+:4]) | 4'($signed({{6{1'b0}},q5e}) >>> $signed(c[0+:3])));
always_ff @(posedge clk) if (!rn) begin wp9<=0; rp10<=0; end else begin if (1'd1 && !q11f) begin wp9<=wp9+1'b1; m8[wp9[2:0]] <= ({{4{1'b1}},q5e} ^ 5'($onehot(6'(q5e)))); end if ((1'($signed(b[3+:5]) * $signed(s[4+:3])) & b[6]) && !q11e) rp10<=rp10+1'b1; end
for (genvar i=0;i<4;i++) always @(posedge clk) if (d[i]) g12[i] <= 2'd0;
assign out0 = g1;
assign out1 = q5;
assign out2 = q5f;
assign out3 = q5e;
assign out4 = q7;
assign out5 = q11;
assign out6 = q11f;
assign out7 = q11e;
assign out8 = g12;
endmodule

//C clk=2@0 rn
module c736000048(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [31:0] out0, output [3:0] out1, output [3:0] out2, output [32:0] out3, output [0:0] out4, output [0:0] out5, output [7:0] out6);
logic [31:0] g1;
logic [3:0] bx2,by3; logic [3:0] bx2t;
logic [32:0] m4 [4]; logic [2:0] wp5, rp6; wire q7f = (wp5=={~rp6[2],rp6[1:0]}), q7e = wp5==rp6; wire [32:0] q7=m4[rp6[1:0]];
function automatic logic [7:0] f8(input logic [7:0] x); f8 = 8'd5; for (int i=7;i>=0;i--) begin if (!x[i]) continue; f8 = f8 + 8'(i); if (f8[0]) return x; end endfunction
logic [7:0] o9; assign o9 = f8(((s[4] ? g1[21+:8] : 8'(c)) - {7'(q7f),bx2[1]}));
always @(posedge clk) if (s[0]) g1[7-3'(3'((w[30+:3] ^ a[0+:3]) * (s[2+:3] * b[4+:3])))] = ((s[6] - c[0]) ? (~d[11]) : (a[0] ^ s[4]));
always @(posedge clk) if (((a[0] ? b[3] : w[13]) ? 1'd1 : 1'd0)) g1[15-3'(3'((~a[2+:3]) + (a[4+:3] & b[2+:3])))] = (!9'(b)) ^ g1[8];
always @(negedge clk) if (b[1]) g1[23-3'(3'($signed(7'(c)) >>> $signed(3'(e))))] = 1'd1;
always @(posedge clk) if (1'd0) g1[31-3'(3'd2)] = d[4];
always @(posedge clk) begin bx2t = ((~w[9+:4]) ^ {d[9+:3],e}); if ((~(~&w[50+:4]))) bx2t = bx2t + bx2; bx2t[c[0+:2]] = ~bx2t[0]; bx2 <= bx2t; {by3[0],by3[3:1]} <= bx2t ^ 4'($clog2(d[6+:6])); end
always @(posedge clk) begin if ((~1'd1) && !q7f) begin wp5<=wp5+1'b1; m4[wp5[1:0]] <= 33'd15068; end if ((~(c[1+:3] != 3'd3)) && !q7e) rp6<=rp6+1'b1; end
assign out0 = g1;
assign out1 = bx2;
assign out2 = by3;
assign out3 = q7;
assign out4 = q7f;
assign out5 = q7e;
assign out6 = o9;
endmodule

//C clk=2@0 rn
module c736000049(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [15:0] out0, output [7:0] out1);
logic [15:0] g1;
logic [3:0][1:0] g2;
always @(posedge clk) if (a[6]) g1[{2'd0,2'(~{b[6],a[7]})}] <= ((s[2] ? s[4] : d[10]) ^ c[2]);
always_ff @(posedge clk or negedge rn) if (!rn) g1[4+:4] <= 13; else if (1'($signed(w[28+:7]) >>> $signed(d[4+:4]))) g1[{2'd1,2'(2'd3 * (c[2+:2] ^ c[2+:2]))}] <= (1'($signed(b[3+:5]) >>> $signed(d[3+:3])) + (c[1] ? a[5] : c[3]));
always @(posedge clk) if ((^(9'(e) + 9'(c)))) g1[{2'd2,2'((c[2+:2] ^ 2'(e)) >> w[40+:2])}] <= ((12'(c) >> w[2+:3]) >= 12'd1838);
always @(posedge clk) if (((a[2+:3] != 3'd3) >>> s[4+:2])) g1[{2'd3,w[9+:2]}] <= ((b[3] ^ b[5]) ? (w[54] * e) : (d[6] * e)) ^ g1[12];
for (genvar i=0;i<4;i++) always @(posedge clk) if (d[i]) g2[i] = 2'($signed(b[5+:3]) >>> $signed(6'(e)));
assign out0 = g1;
assign out1 = g2;
endmodule

//C clk=2@0 rn
module c736000050(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [5:0] out0, output [2:0] out1, output [7:0] out2, output [15:0] out3);
typedef enum logic [2:0] {T10=3'd0, T11=3'd6, T12=3'd5, T13=3'd1, T14=3'd4} t1; t1 st2, st2n; logic [5:0] o3;
logic dv4; logic [7:0] dv4q;
logic [15:0] g5;
always_comb begin st2n = st2; o3 = 6'd26; case (st2) T10: {o3[5:2],o3[1:0]} = ((w[0+:6] ^ d[8+:6]) >>> s[3+:2]); T11: begin if (1'd0) st2n=T10; else if ((({{2{1'b0}},e} < w[30+:3]) & 1'd1)) begin st2n=st2.next(); end o3[2] = ((c[1] ^ c[0]) >>> 2'(e)); end T12: begin st2n = ((d[2] ^ c[1]) * 1'($signed(5'(e)) >>> $signed(b[0+:6]))) ? T12 : T10; o3 = s[1+:6]; end T13: {o3[5:2],o3[1:0]} = (~6'd57); T14: begin if (((w[68] * e) ^ b[7])) st2n=T13; else if (((s >= 8'd46) ^ (b[2+:3] != d[6+:3]))) begin st2n=st2.next(); end o3[2] = (d[10] ^ c[1]); end default: st2n = T10; endcase end
always_ff @(posedge clk or negedge rn) if (!rn) st2 <= T10; else st2 <= st2n;
always @(posedge clk or negedge rn) if (!rn) dv4 <= 0; else dv4 <= ~dv4; always @(posedge dv4 or negedge rn) if (!rn) dv4q <= 0; else dv4q <= dv4q + 8'd148;
always @(posedge clk) if (e) g5[0+2'(2'(o3[0+:2] >>> {{2{1'b0}},e}))] = (|(a[4+:2] * o3[1+:2]));
always @(posedge clk) if (c[1]) g5[4+2'(2'((o3[3+:2] + c[2+:2]) - dv4q[3+:2]))] = 1'($signed(s[1+:5]) * $signed(b[3+:4]));
always @(negedge clk) if (((^o3[0+:4]) ? (d[15] ? c[0] : e) : (b[1] ^ o3[3]))) g5[8+2'(2'((~a[3+:2]) - (s[3+:2] + c[1+:2])))] = 1'd1;
always @(posedge clk) if (((~d[13]) ^ 1'd1)) g5[12+2'(2'((dv4q[2+:2] * d[12+:2]) + (dv4q[6+:2] ^ a[3+:2])))] = ((d[13] + c[1]) & s[6]) ^ g5[12];
assign out0 = o3;
assign out1 = st2;
assign out2 = dv4q;
assign out3 = g5;
endmodule

//C clk=2@0 rn
module c736000051(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [11:0] out0, output [14:0] out1, output [14:0] out2);
function automatic logic [11:0] f1(input logic [11:0] x); if (x[7]) return (x - x); f1 = 12'(a[w[23+:2]]); endfunction
logic [11:0] o2; assign o2 = f1((~(12'(e) & 12'(c))));
typedef struct packed { logic [3:0] f0; logic [2:0] f1; logic [7:0] f2; } t3; t3 sr4, sr4n;
always_comb begin sr4n = sr4; sr4n.f1[0] = 1'd0; sr4n.f1 = d[1+:3]; sr4n.f1[0] = (12'(a[d[13+:2]]) >= 12'd942); end
always_ff @(posedge clk or negedge rn) if (!rn) sr4 <= '{default:'1}; else sr4 <= sr4n;
assign out0 = o2;
assign out1 = sr4;
assign out2 = sr4n;
endmodule

//C clk=2@0 rn
module c736000052(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [7:0] out0, output [7:0] out1, output [7:0] out2, output [15:0] out3);
function automatic logic [7:0] f1(input logic [7:0] x); logic [7:0] t; t = x; for (int i=0;i<8;i++) begin if (t[0]) break; t = t >> 1; end return t ^ {(x[3] ? x[2+:4] : x[0+:4]),(x[4+:4] ^ {{3{1'b0}},e})}; endfunction
logic [7:0] o2; assign o2 = f1((~(8'(e) * {{7{1'b1}},e})));
logic [7:0] bx3,by4; logic [7:0] bx3t;
logic [1:0][7:0] rf5 [4]; logic [15:0] q6;
always @(posedge clk) begin bx3t = 8'(w[s[1+:3]]); if (a[6]) bx3t = bx3t + bx3; bx3t[s[5+:2]] = ~bx3t[0]; bx3 <= bx3t; {by4[0],by4[7:1]} <= bx3t ^ 8'd246; end
always @(posedge clk) begin for (int i=0;i<2;i++) if (d[i+2]) rf5[w[33+:2]][i] <= (~(o2 >>> o2[0+:2])); q6 <= rf5[((~w[55+:2]) - (a[1+:2] + s[4+:2]))]; end
assign out0 = o2;
assign out1 = bx3;
assign out2 = by4;
assign out3 = q6;
endmodule

module t(input  clk, input  rn_, input [7:0] a__7_0_, input [7:0] b__7_0_, input [3:0] c__3_0_, input [15:0] d__15_0_, input  e_, input signed [7:0] s_signed__7_0_, input [71:0] w__71_0_, output [7:0] o0_out0, output [15:0] o0_out1, output [0:0] o0_out2, output [0:0] o0_out3, output [3:0] o1_out0, output [7:0] o1_out1, output [9:0] o2_out0, output [9:0] o2_out1, output [7:0] o2_out2, output [7:0] o3_out0, output [0:0] o3_out1, output [0:0] o3_out2, output [7:0] o3_out3, output [7:0] o4_out0, output [11:0] o4_out1, output [7:0] o5_out0, output [15:0] o5_out1, output [15:0] o5_out2, output [11:0] o5_out3, output [3:0] o6_out0, output [7:0] o6_out1, output [31:0] o7_out0, output [15:0] o7_out1, output [0:0] o7_out2, output [0:0] o7_out3, output [7:0] o8_out0, output [3:0] o8_out1, output [5:0] o8_out2, output [2:0] o8_out3, output [7:0] o8_out4, output [5:0] o8_out5, output [2:0] o8_out6, output [7:0] o9_out0, output [0:0] o9_out1, output [0:0] o9_out2, output [7:0] o9_out3, output [7:0] o9_out4, output [15:0] o10_out0, output [11:0] o10_out1, output [15:0] o10_out2, output [2:0] o10_out3, output [7:0] o11_out0, output [7:0] o11_out1, output [7:0] o11_out2, output [7:0] o11_out3, output [31:0] o11_out4, output [7:0] o12_out0, output [7:0] o12_out1, output [3:0] o12_out2, output [3:0] o13_out0, output [3:0] o13_out1, output [15:0] o13_out2, output [3:0] o14_out0, output [3:0] o14_out1, output [3:0] o14_out2, output [5:0] o14_out3, output [2:0] o14_out4, output [7:0] o14_out5, output [11:0] o15_out0, output [11:0] o15_out1, output [5:0] o15_out2, output [2:0] o15_out3, output [7:0] o16_out0, output [7:0] o16_out1, output [6:0] o16_out2, output [6:0] o16_out3, output [7:0] o16_out4, output [7:0] o16_out5, output [3:0] o17_out0, output [7:0] o17_out1, output [0:0] o17_out2, output [0:0] o17_out3, output [3:0] o17_out4, output [3:0] o17_out5, output [15:0] o18_out0, output [0:0] o18_out1, output [5:0] o18_out2, output [2:0] o18_out3, output [7:0] o18_out4, output [7:0] o19_out0, output [3:0] o19_out1, output [7:0] o19_out2, output [7:0] o19_out3, output [7:0] o19_out4, output [11:0] o19_out5, output [11:0] o20_out0, output [15:0] o20_out1, output [5:0] o20_out2, output [2:0] o20_out3, output [15:0] o20_out4, output [3:0] o20_out5, output [3:0] o21_out0, output [3:0] o21_out1, output [31:0] o21_out2, output [7:0] o21_out3, output [31:0] o21_out4, output [16:0] o22_out0, output [16:0] o22_out1, output [11:0] o22_out2, output [7:0] o22_out3, output [7:0] o22_out4, output [15:0] o22_out5, output [11:0] o23_out0, output [0:0] o23_out1, output [7:0] o23_out2, output [7:0] o23_out3, output [0:0] o23_out4, output [11:0] o24_out0, output [4:0] o24_out1, output [3:0] o24_out2, output [3:0] o24_out3, output [3:0] o24_out4, output [31:0] o25_out0, output [3:0] o25_out1, output [31:0] o26_out0, output [16:0] o26_out1, output [16:0] o26_out2, output [7:0] o26_out3, output [7:0] o27_out0, output [7:0] o27_out1, output [17:0] o27_out2, output [17:0] o27_out3, output [3:0] o27_out4, output [31:0] o28_out0, output [7:0] o28_out1, output [7:0] o28_out2, output [7:0] o28_out3, output [2:0] o28_out4, output [3:0] o29_out0, output [7:0] o29_out1, output [3:0] o29_out2, output [3:0] o29_out3, output [7:0] o30_out0, output [0:0] o30_out1, output [0:0] o30_out2, output [5:0] o30_out3, output [2:0] o30_out4, output [7:0] o31_out0, output [3:0] o31_out1, output [5:0] o31_out2, output [5:0] o31_out3, output [0:0] o31_out4, output [4:0] o32_out0, output [15:0] o32_out1, output [0:0] o32_out2, output [0:0] o32_out3, output [31:0] o33_out0, output [3:0] o33_out1, output [3:0] o33_out2, output [7:0] o33_out3, output [3:0] o34_out0, output [3:0] o34_out1, output [7:0] o34_out2, output [7:0] o34_out3, output [3:0] o34_out4, output [3:0] o34_out5, output [3:0] o34_out6, output [7:0] o35_out0, output [15:0] o35_out1, output [7:0] o35_out2, output [0:0] o35_out3, output [0:0] o35_out4, output [11:0] o35_out5, output [15:0] o36_out0, output [11:0] o36_out1, output [3:0] o36_out2, output [4:0] o37_out0, output [15:0] o37_out1, output [7:0] o38_out0, output [11:0] o38_out1, output [4:0] o39_out0, output [7:0] o39_out1, output [7:0] o40_out0, output [7:0] o40_out1, output [3:0] o41_out0, output [3:0] o41_out1, output [15:0] o41_out2, output [3:0] o41_out3, output [12:0] o41_out4, output [12:0] o41_out5, output [15:0] o42_out0, output [7:0] o42_out1, output [0:0] o42_out2, output [0:0] o42_out3, output [3:0] o42_out4, output [4:0] o42_out5, output [0:0] o42_out6, output [0:0] o42_out7, output [7:0] o42_out8, output [31:0] o43_out0, output [3:0] o43_out1, output [3:0] o43_out2, output [32:0] o43_out3, output [0:0] o43_out4, output [0:0] o43_out5, output [7:0] o43_out6, output [15:0] o44_out0, output [7:0] o44_out1, output [5:0] o45_out0, output [2:0] o45_out1, output [7:0] o45_out2, output [15:0] o45_out3, output [11:0] o46_out0, output [14:0] o46_out1, output [14:0] o46_out2, output [7:0] o47_out0, output [7:0] o47_out1, output [7:0] o47_out2, output [15:0] o47_out3);
 c736000000 u0(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o0_out0), .out1(o0_out1), .out2(o0_out2), .out3(o0_out3));
 c736000001 u1(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o1_out0), .out1(o1_out1));
 c736000002 u2(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o2_out0), .out1(o2_out1), .out2(o2_out2));
 c736000003 u3(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o3_out0), .out1(o3_out1), .out2(o3_out2), .out3(o3_out3));
 c736000004 u4(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o4_out0), .out1(o4_out1));
 c736000005 u5(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o5_out0), .out1(o5_out1), .out2(o5_out2), .out3(o5_out3));
 c736000006 u6(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o6_out0), .out1(o6_out1));
 c736000008 u7(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o7_out0), .out1(o7_out1), .out2(o7_out2), .out3(o7_out3));
 c736000009 u8(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o8_out0), .out1(o8_out1), .out2(o8_out2), .out3(o8_out3), .out4(o8_out4), .out5(o8_out5), .out6(o8_out6));
 c736000010 u9(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o9_out0), .out1(o9_out1), .out2(o9_out2), .out3(o9_out3), .out4(o9_out4));
 c736000011 u10(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o10_out0), .out1(o10_out1), .out2(o10_out2), .out3(o10_out3));
 c736000012 u11(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o11_out0), .out1(o11_out1), .out2(o11_out2), .out3(o11_out3), .out4(o11_out4));
 c736000013 u12(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o12_out0), .out1(o12_out1), .out2(o12_out2));
 c736000014 u13(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o13_out0), .out1(o13_out1), .out2(o13_out2));
 c736000015 u14(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o14_out0), .out1(o14_out1), .out2(o14_out2), .out3(o14_out3), .out4(o14_out4), .out5(o14_out5));
 c736000016 u15(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o15_out0), .out1(o15_out1), .out2(o15_out2), .out3(o15_out3));
 c736000017 u16(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o16_out0), .out1(o16_out1), .out2(o16_out2), .out3(o16_out3), .out4(o16_out4), .out5(o16_out5));
 c736000018 u17(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o17_out0), .out1(o17_out1), .out2(o17_out2), .out3(o17_out3), .out4(o17_out4), .out5(o17_out5));
 c736000019 u18(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o18_out0), .out1(o18_out1), .out2(o18_out2), .out3(o18_out3), .out4(o18_out4));
 c736000020 u19(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o19_out0), .out1(o19_out1), .out2(o19_out2), .out3(o19_out3), .out4(o19_out4), .out5(o19_out5));
 c736000021 u20(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o20_out0), .out1(o20_out1), .out2(o20_out2), .out3(o20_out3), .out4(o20_out4), .out5(o20_out5));
 c736000022 u21(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o21_out0), .out1(o21_out1), .out2(o21_out2), .out3(o21_out3), .out4(o21_out4));
 c736000023 u22(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o22_out0), .out1(o22_out1), .out2(o22_out2), .out3(o22_out3), .out4(o22_out4), .out5(o22_out5));
 c736000024 u23(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o23_out0), .out1(o23_out1), .out2(o23_out2), .out3(o23_out3), .out4(o23_out4));
 c736000025 u24(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o24_out0), .out1(o24_out1), .out2(o24_out2), .out3(o24_out3), .out4(o24_out4));
 c736000026 u25(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o25_out0), .out1(o25_out1));
 c736000027 u26(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o26_out0), .out1(o26_out1), .out2(o26_out2), .out3(o26_out3));
 c736000028 u27(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o27_out0), .out1(o27_out1), .out2(o27_out2), .out3(o27_out3), .out4(o27_out4));
 c736000029 u28(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o28_out0), .out1(o28_out1), .out2(o28_out2), .out3(o28_out3), .out4(o28_out4));
 c736000031 u29(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o29_out0), .out1(o29_out1), .out2(o29_out2), .out3(o29_out3));
 c736000032 u30(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o30_out0), .out1(o30_out1), .out2(o30_out2), .out3(o30_out3), .out4(o30_out4));
 c736000033 u31(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o31_out0), .out1(o31_out1), .out2(o31_out2), .out3(o31_out3), .out4(o31_out4));
 c736000034 u32(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o32_out0), .out1(o32_out1), .out2(o32_out2), .out3(o32_out3));
 c736000035 u33(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o33_out0), .out1(o33_out1), .out2(o33_out2), .out3(o33_out3));
 c736000036 u34(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o34_out0), .out1(o34_out1), .out2(o34_out2), .out3(o34_out3), .out4(o34_out4), .out5(o34_out5), .out6(o34_out6));
 c736000037 u35(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o35_out0), .out1(o35_out1), .out2(o35_out2), .out3(o35_out3), .out4(o35_out4), .out5(o35_out5));
 c736000039 u36(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o36_out0), .out1(o36_out1), .out2(o36_out2));
 c736000040 u37(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o37_out0), .out1(o37_out1));
 c736000041 u38(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o38_out0), .out1(o38_out1));
 c736000043 u39(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o39_out0), .out1(o39_out1));
 c736000044 u40(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o40_out0), .out1(o40_out1));
 c736000045 u41(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o41_out0), .out1(o41_out1), .out2(o41_out2), .out3(o41_out3), .out4(o41_out4), .out5(o41_out5));
 c736000046 u42(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o42_out0), .out1(o42_out1), .out2(o42_out2), .out3(o42_out3), .out4(o42_out4), .out5(o42_out5), .out6(o42_out6), .out7(o42_out7), .out8(o42_out8));
 c736000048 u43(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o43_out0), .out1(o43_out1), .out2(o43_out2), .out3(o43_out3), .out4(o43_out4), .out5(o43_out5), .out6(o43_out6));
 c736000049 u44(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o44_out0), .out1(o44_out1));
 c736000050 u45(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o45_out0), .out1(o45_out1), .out2(o45_out2), .out3(o45_out3));
 c736000051 u46(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o46_out0), .out1(o46_out1), .out2(o46_out2));
 c736000052 u47(.clk(clk), .rn(rn_), .a(a__7_0_), .b(b__7_0_), .c(c__3_0_), .d(d__15_0_), .e(e_), .s(s_signed__7_0_), .w(w__71_0_), .out0(o47_out0), .out1(o47_out1), .out2(o47_out2), .out3(o47_out3));
endmodule
