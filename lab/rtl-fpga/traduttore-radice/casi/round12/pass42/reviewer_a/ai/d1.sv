// other ordinary shapes written by hand: scoreboards, credits, saturating counters, TLB, DMA, aligners
module e1(input clk, rst, input [3:0] iv, input [3:0][5:0] ia, input [3:0][31:0] id, input stall, output logic [31:0] sum, output logic [3:0] ack); // 4-port write arbitration into one packed line of 2048 bits
 logic [63:0][31:0] line; logic [63:0] vld; logic [3:0] hit;
 always_comb begin ack = '0; hit = '0; for (int p = 0; p < 4; p++) begin hit[p] = 0; for (int q = 0; q < p; q++) if (iv[q] && ia[q][5:2] == ia[p][5:2]) hit[p] = 1; ack[p] = iv[p] & ~hit[p] & ~stall; end end
 always_ff @(posedge clk) if (rst) begin vld <= '0; line <= '0; end else for (int p = 0; p < 4; p++) if (ack[p]) begin line[ia[p]] <= vld[ia[p]] ? line[ia[p]] + id[p] : id[p]; vld[ia[p]] <= 1; end
 always_comb begin sum = 0; for (int i = 0; i < 64; i++) if (vld[i]) sum += line[i]; end endmodule
module e2(input clk, rst, input [2:0] inc, dec, input [2:0][3:0] amt, output logic [2:0] ok, output logic [2:0][7:0] c); // credits
 always_ff @(posedge clk or negedge rst) for (int i = 0; i < 3; i++) if (!rst) c[i] <= 8'd16; else case ({inc[i], dec[i]}) 2'b10: c[i] <= (9'(c[i]) + amt[i] > 9'd255) ? 8'hff : c[i] + 8'(amt[i]); 2'b01: c[i] <= c[i] < amt[i] ? 8'd0 : c[i] - 8'(amt[i]); 2'b11: ; default: ; endcase
 always_comb foreach (ok[i]) ok[i] = c[i] >= 8'(amt[i]); endmodule
module e3(input clk, input [19:0] va, input we, input [1:0] wi, input [19:0] wt, input [11:0] wp, input [1:0] sz, input inv, output logic [11:0] pa, output logic hit, multi); // CAM with masks
 typedef struct packed {logic v; logic [1:0] sz; logic [19:0] tag; logic [11:0] ppn;} tlb_t; tlb_t e [4]; logic [3:0] h;
 always_ff @(posedge clk) begin if (inv) foreach (e[i]) e[i].v <= 0; if (we) e[wi] <= '{v: 1, sz: sz, tag: wt, ppn: wp}; end
 always_comb begin h = '0; pa = 'x; for (int i = 0; i < 4; i++) begin h[i] = e[i].v & ((va ^ e[i].tag) >> (4 * e[i].sz)) == 0; if (h[i]) pa = e[i].ppn; end if (h == 0) pa = '0; hit = |h; multi = (h & (h - 1)) != 0; end endmodule
module e4(input clk, rst, input v, input [127:0] d, input [4:0] n, output logic ov, output logic [127:0] o, output logic [5:0] lv); // byte aligner
 logic [255:0] b; logic [5:0] c; wire [5:0] c2 = c + (v ? 6'(n) : 6'd0); always_ff @(posedge clk) if (rst) begin b <= '0; c <= 0; ov <= 0; end else begin ov <= 0; if (v && n <= 16 && c < 16) begin logic [255:0] t; t = b | (256'(d & ((128'd1 << (8 * n)) - 1)) << (8 * c)); if (c2 >= 16) begin o <= t[127:0]; ov <= 1; b <= t >> 128; c <= c2 - 16; end else begin b <= t; c <= c2; end end end assign lv = c; endmodule
module e5(input clk, rst, input signed [7:0][15:0] a, b, input en, output logic signed [39:0] acc, output logic signed [15:0] q); // dot product, pipelined, rounding to nearest even
 logic signed [7:0][31:0] p; logic signed [34:0] s; logic e1, e2; always_ff @(posedge clk) begin for (int i = 0; i < 8; i++) p[i] <= $signed(a[i]) * $signed(b[i]); s <= 35'sd0; begin logic signed [34:0] t; t = 0; for (int i = 0; i < 8; i++) t += $signed(p[i]); s <= t; end {e2, e1} <= {e1, en}; if (rst) acc <= 0; else if (e2) acc <= acc + s; end
 logic signed [39:0] r; always_comb begin r = (acc >>> 8) + 40'(acc[7] & (|acc[6:0] | acc[8])); q = r > 40'sd32767 ? 16'sh7fff : r < -40'sd32768 ? 16'sh8000 : 16'(r); end endmodule
module e6(input clk, input [15:0] a, b, output logic [15:0] y); // bf16 multiply with rounding and specials
 logic s; logic [8:0] e; logic [15:0] m; logic [7:0] f; logic g, st, nan, inf, z; always_comb begin s = a[15] ^ b[15]; m = {1'b1, a[6:0]} * {1'b1, b[6:0]}; e = 9'(a[14:7]) + b[14:7] - 9'd127 + 9'(m[15]); nan = (&a[14:7] & |a[6:0]) | (&b[14:7] & |b[6:0]) | (&a[14:7] & ~|b[14:7]) | (&b[14:7] & ~|a[14:7]); inf = &a[14:7] | &b[14:7]; z = ~|a[14:7] | ~|b[14:7]; if (m[15]) begin f = {1'b0, m[14:8]}; g = m[7]; st = |m[6:0]; end else begin f = {1'b0, m[13:7]}; g = m[6]; st = |m[5:0]; end f = f + 8'(g & (st | f[0])); if (f[7]) e = e + 1; end
 always_ff @(posedge clk) unique case (1'b1) nan: y <= 16'h7fc0; inf & ~nan: y <= {s, 15'h7f80}; z & ~nan & ~inf: y <= {s, 15'h0}; default: y <= $signed(e) <= 0 ? {s, 15'h0} : e >= 255 ? {s, 15'h7f80} : {s, e[7:0], f[6:0]}; endcase endmodule
