//T aes_round
//T sha256
//T chacha
//T keccak
//T crc_par
//T scr
//T enc8b10b
//T gfmul
package aesp;
  function automatic logic [7:0] xt(input logic [7:0] b); return {b[6:0],1'b0} ^ (8'h1b & {8{b[7]}}); endfunction
  function automatic logic [7:0] gm(input logic [7:0] a, b); logic [7:0] p, x; p = 0; x = a; for (int i=0;i<8;i++) begin if (b[i]) p ^= x; x = xt(x); end return p; endfunction
  function automatic logic [7:0] inv(input logic [7:0] a); logic [7:0] r, s; r = 8'd1; s = a; for (int i=0;i<7;i++) begin s = gm(s,s); r = gm(r,s); end return r; endfunction
  function automatic logic [7:0] sb(input logic [7:0] a); logic [7:0] i; i = inv(a); return i ^ {i[6:0],i[7]} ^ {i[5:0],i[7:6]} ^ {i[4:0],i[7:5]} ^ {i[3:0],i[7:4]} ^ 8'h63; endfunction
  function automatic logic [31:0] mix(input logic [31:0] c); logic [7:0] a0,a1,a2,a3; {a0,a1,a2,a3} = c; return {xt(a0)^xt(a1)^a1^a2^a3, a0^xt(a1)^xt(a2)^a2^a3, a0^a1^xt(a2)^xt(a3)^a3, xt(a0)^a0^a1^a2^xt(a3)}; endfunction
  localparam logic [7:0] SBOX [256] = '{8'h63,8'h0a,8'hb1,8'h58,8'hff,8'ha6,8'h4d,8'hf4,8'h9b,8'h42,8'he9,8'h90,8'h37,8'hde,8'h85,8'h2c,8'hd3,8'h7a,8'h21,8'hc8,8'h6f,8'h16,8'hbd,8'h64,8'h0b,8'hb2,8'h59,8'h00,8'ha7,8'h4e,8'hf5,8'h9c,8'h43,8'hea,8'h91,8'h38,8'hdf,8'h86,8'h2d,8'hd4,8'h7b,8'h22,8'hc9,8'h70,8'h17,8'hbe,8'h65,8'h0c,8'hb3,8'h5a,8'h01,8'ha8,8'h4f,8'hf6,8'h9d,8'h44,8'heb,8'h92,8'h39,8'he0,8'h87,8'h2e,8'hd5,8'h7c,8'h23,8'hca,8'h71,8'h18,8'hbf,8'h66,8'h0d,8'hb4,8'h5b,8'h02,8'ha9,8'h50,8'hf7,8'h9e,8'h45,8'hec,8'h93,8'h3a,8'he1,8'h88,8'h2f,8'hd6,8'h7d,8'h24,8'hcb,8'h72,8'h19,8'hc0,8'h67,8'h0e,8'hb5,8'h5c,8'h03,8'haa,8'h51,8'hf8,8'h9f,8'h46,8'hed,8'h94,8'h3b,8'he2,8'h89,8'h30,8'hd7,8'h7e,8'h25,8'hcc,8'h73,8'h1a,8'hc1,8'h68,8'h0f,8'hb6,8'h5d,8'h04,8'hab,8'h52,8'hf9,8'ha0,8'h47,8'hee,8'h95,8'h3c,8'he3,8'h8a,8'h31,8'hd8,8'h7f,8'h26,8'hcd,8'h74,8'h1b,8'hc2,8'h69,8'h10,8'hb7,8'h5e,8'h05,8'hac,8'h53,8'hfa,8'ha1,8'h48,8'hef,8'h96,8'h3d,8'he4,8'h8b,8'h32,8'hd9,8'h80,8'h27,8'hce,8'h75,8'h1c,8'hc3,8'h6a,8'h11,8'hb8,8'h5f,8'h06,8'had,8'h54,8'hfb,8'ha2,8'h49,8'hf0,8'h97,8'h3e,8'he5,8'h8c,8'h33,8'hda,8'h81,8'h28,8'hcf,8'h76,8'h1d,8'hc4,8'h6b,8'h12,8'hb9,8'h60,8'h07,8'hae,8'h55,8'hfc,8'ha3,8'h4a,8'hf1,8'h98,8'h3f,8'he6,8'h8d,8'h34,8'hdb,8'h82,8'h29,8'hd0,8'h77,8'h1e,8'hc5,8'h6c,8'h13,8'hba,8'h61,8'h08,8'haf,8'h56,8'hfd,8'ha4,8'h4b,8'hf2,8'h99,8'h40,8'he7,8'h8e,8'h35,8'hdc,8'h83,8'h2a,8'hd1,8'h78,8'h1f,8'hc6,8'h6d,8'h14,8'hbb,8'h62,8'h09,8'hb0,8'h57,8'hfe,8'ha5,8'h4c,8'hf3,8'h9a,8'h41,8'he8,8'h8f,8'h36,8'hdd,8'h84,8'h2b,8'hd2,8'h79,8'h20,8'hc7,8'h6e,8'h15,8'hbc};
endpackage
module aes_round import aesp::*; (input logic clk, ld, input logic [127:0] pt, k, output logic [127:0] st, output logic [31:0] x);
  logic [3:0][3:0][7:0] s, sr, sub; logic [127:0] m; logic [3:0] rnd;
  assign s = st;
  always_comb begin for (int c=0;c<4;c++) for (int r=0;r<4;r++) sub[c][r] = SBOX[s[c][r]]; for (int c=0;c<4;c++) for (int r=0;r<4;r++) sr[c][3-r] = sub[(c+4-r)%4][3-r]; for (int c=0;c<4;c++) m[c*32+:32] = mix(sr[c]); end
  always_ff @(posedge clk) if (ld) begin st <= pt ^ k; rnd <= 1; end else begin st <= (rnd == 10 ? sr : m) ^ k ^ {124'b0, rnd}; rnd <= rnd == 10 ? rnd : rnd + 1; end
  assign x = {sb(pt[7:0]), sb(pt[15:8]), gm(pt[23:16], k[7:0]), sb(8'h53)};
endmodule
module sha256 (input logic clk, rst_n, init, next, input logic [511:0] blk, output logic [255:0] dig, output logic rdy);
  logic [31:0] w [16]; logic [31:0] a,b,c,d,e,f,g,h; logic [31:0] H [8]; logic [6:0] t; logic run;
  function automatic logic [31:0] rr(input logic [31:0] x, input int n); return (x >> n) | (x << (32-n)); endfunction
  function automatic logic [31:0] K(input logic [5:0] i); case (i) 0: K=32'h428a2f98; 1: K=32'h71374491; 2: K=32'hb5c0fbcf; 3: K=32'he9b5dba5; 63: K=32'hc67178f2; default: K = {26'h2bad5, i} * 32'h9e3779b9; endcase endfunction
  wire [31:0] s1 = rr(e,6)^rr(e,11)^rr(e,25), ch = (e&f)^(~e&g), t1 = h+s1+ch+K(t[5:0])+w[0], s0 = rr(a,2)^rr(a,13)^rr(a,22), mj=(a&b)^(a&c)^(b&c), t2=s0+mj;
  wire [31:0] nw = (rr(w[14],17)^rr(w[14],19)^(w[14]>>10)) + w[9] + (rr(w[1],7)^rr(w[1],18)^(w[1]>>3)) + w[0];
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin run <= 0; t <= 0; rdy <= 1; H <= '{32'h6a09e667,32'hbb67ae85,32'h3c6ef372,32'ha54ff53a,32'h510e527f,32'h9b05688c,32'h1f83d9ab,32'h5be0cd19}; {a,b,c,d,e,f,g,h} <= '0; for (int i=0;i<16;i++) w[i] <= 0; end
    else if ((init|next) && rdy) begin run <= 1; rdy <= 0; t <= 0; for (int i=0;i<16;i++) w[i] <= blk[(15-i)*32+:32]; {a,b,c,d,e,f,g,h} <= {H[0],H[1],H[2],H[3],H[4],H[5],H[6],H[7]}; end
    else if (run) begin {h,g,f,e,d,c,b,a} <= {g,f,e,d+t1,c,b,a,t1+t2}; for (int i=0;i<15;i++) w[i] <= w[i+1]; w[15] <= nw; t <= t+1;
      if (t==63) run <= 0; end
    else if (!rdy) begin rdy <= 1; H[0] <= H[0]+a; H[1]<=H[1]+b; H[2]<=H[2]+c; H[3]<=H[3]+d; H[4]<=H[4]+e; H[5]<=H[5]+f; H[6]<=H[6]+g; H[7]<=H[7]+h; end
  assign dig = {H[0],H[1],H[2],H[3],H[4],H[5],H[6],H[7]};
endmodule
module chacha (input logic clk, ld, input logic [511:0] si, output logic [511:0] so);
  typedef logic [15:0][31:0] st_t; st_t s; logic phase;
  function automatic logic [3:0][31:0] qr(input logic [31:0] a, b, c, d); a += b; d ^= a; d = {d[15:0], d[31:16]}; c += d; b ^= c; b = {b[19:0], b[31:20]}; a += b; d ^= a; d = {d[23:0], d[31:24]}; c += d; b ^= c; b = {b[24:0], b[31:25]}; return {d,c,b,a}; endfunction
  st_t n;
  always_comb begin n = s; if (!phase) for (int i=0;i<4;i++) {n[12+i],n[8+i],n[4+i],n[i]} = qr(s[i],s[4+i],s[8+i],s[12+i]); else for (int i=0;i<4;i++) {n[12+(i+3)%4],n[8+(i+2)%4],n[4+(i+1)%4],n[i]} = qr(s[i],s[4+(i+1)%4],s[8+(i+2)%4],s[12+(i+3)%4]); end
  always_ff @(posedge clk) if (ld) begin s <= si; phase <= 0; end else begin s <= n; phase <= ~phase; end
  assign so = s;
endmodule
module keccak (input logic clk, ld, input logic [1599:0] d, output logic [1599:0] q);
  typedef logic [4:0][4:0][63:0] a_t; a_t s, th, rp, chi; logic [4:0][63:0] c, dd; logic [4:0] rc;
  function automatic int off(int x, int y); int t[25]; t = '{0,1,62,28,27,36,44,6,55,20,3,10,43,25,39,41,45,15,21,8,18,2,61,56,14}; return t[5*y+x]; endfunction
  for (genvar x=0;x<5;x++) begin : X
    assign c[x] = s[0][x]^s[1][x]^s[2][x]^s[3][x]^s[4][x]; assign dd[x] = c[(x+4)%5] ^ {c[(x+1)%5][62:0], c[(x+1)%5][63]};
    for (genvar y=0;y<5;y++) begin : Y localparam int O = off(x,y); assign th[y][x] = s[y][x]^dd[x]; if (O==0) assign rp[(2*x+3*y)%5][y] = th[y][x]; else assign rp[(2*x+3*y)%5][y] = {th[y][x][63-O:0], th[y][x][63-:O]}; assign chi[y][x] = rp[y][x] ^ (~rp[y][(x+1)%5] & rp[y][(x+2)%5]); end
  end
  always_ff @(posedge clk) if (ld) begin s <= d; rc <= 0; end else begin s <= chi; s[0][0] <= chi[0][0] ^ {59'h0, rc}; rc <= rc + 1; end
  assign q = s;
endmodule
module crc_par #(W=32)(input logic clk, rst, en, input logic [W-1:0] d, input logic [1:0] n, output logic [31:0] crc, output logic [15:0] c16);
  function automatic logic [31:0] step(input logic [31:0] c, input logic [7:0] x); for (int i=0;i<8;i++) c = (c[0]^x[i]) ? (c>>1)^32'hedb88320 : c>>1; return c; endfunction
  logic [31:0] nx; always_comb begin nx = crc; for (int b=0;b<4;b++) if (b <= n) nx = step(nx, d[8*b+:8]); end
  always_ff @(posedge clk) if (rst) crc <= '1; else if (en) crc <= nx;
  always_ff @(posedge clk) if (rst) c16 <= 16'hffff; else if (en) begin : l automatic logic [15:0] c; c = c16; for (int i=W-1;i>=0;i--) begin logic fb; fb = c[15]^d[i]; c = {c[14:0],1'b0}; if (fb) c ^= 16'h1021; end c16 <= c; end
endmodule
module scr (input clk, input [65:0] d, output reg [65:0] q, output [57:0] so, input byp); reg [57:0] s = '1; reg [57:0] x; reg [63:0] o; integer i;
  always @(*) begin x = s; for (i=0;i<64;i=i+1) begin o[i] = d[i+2] ^ x[38] ^ x[57]; x = {x[56:0], o[i]}; end end
  always @(posedge clk) begin s <= x; q <= byp ? d : {o, d[1:0]}; end assign so = s; endmodule
module enc8b10b (input logic clk, rst, input logic [7:0] d, input logic k, output logic [9:0] q, output logic rd);
  logic [5:0] s6; logic [3:0] s4; logic inv6, inv4, r1; wire [4:0] x = d[4:0]; wire [2:0] y = d[7:5];
  always_comb begin case (x) 0: s6=6'b100111; 1: s6=6'b011101; 2: s6=6'b101101; 3: s6=6'b110001; 4: s6=6'b110101; 5: s6=6'b101001; 6: s6=6'b011001; 7: s6=6'b111000; 28: s6 = k ? 6'b001111 : 6'b001110; default: s6 = {x, ^x}; endcase
    inv6 = rd & ($countones(s6) != 3 | x == 7); r1 = rd ^ ($countones(s6) != 3);
    unique0 case (y) 0: s4=4'b1011; 1: s4=4'b1001; 2: s4=4'b0101; 3: s4=4'b1100; 4: s4=4'b1101; 5: s4=4'b1010; 6: s4=4'b0110; 7: s4 = (k | (~r1 & x inside {17,18,20}) | (r1 & x inside {[11:14]})) ? 4'b0111 : 4'b1110; endcase
    inv4 = r1 & ($countones(s4) != 2 | y == 3); end
  always_ff @(posedge clk or posedge rst) if (rst) begin rd <= 0; q <= 0; end else begin q <= {s6 ^ {6{inv6}}, s4 ^ {4{inv4}}}; rd <= r1 ^ ($countones(s4) != 2); end
endmodule
module gfmul (input logic clk, st, input logic [127:0] h, x, output logic [127:0] z, output logic done); logic [127:0] v; logic [6:0] i; logic [127:0] a;
  always_ff @(posedge clk) if (st) begin z <= 0; v <= h; i <= 0; a <= x; done <= 0; end else if (!done) begin for (int n=0;n<8;n++) begin end z <= z ^ (a[127] ? v : '0); a <= a << 1; v <= v[0] ? {8'he1, 120'h0} ^ (v >> 1) : v >> 1; i <= i + 1; done <= &i; end
endmodule
