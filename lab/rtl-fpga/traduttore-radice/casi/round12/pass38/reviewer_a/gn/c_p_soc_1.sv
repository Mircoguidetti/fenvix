module cbuf(input i, output o); assign o = i; endmodule
module fifo #(parameter W=8, D=4)(input clk, rst, push, pop, input [W-1:0] d, output [W-1:0] q, output full, empty); logic [W-1:0] m [D]; logic [$clog2(D):0] n; logic [$clog2(D)-1:0] w, r; assign full = n == D; assign empty = n == 0; assign q = empty ? '0 : m[r]; always_ff @(posedge clk or posedge rst) if (rst) begin n <= 0; w <= 0; r <= 0; end else begin if (push && !full) begin m[w] <= d; w <= w == D-1 ? '0 : w + 1'b1; end if (pop && !empty) r <= r == D-1 ? '0 : r + 1'b1; n <= n + (push && !full) - (pop && !empty); end endmodule
module pipe #(parameter N=2)(input clk, en, input [7:0] d, output [7:0] q); if (N == 1) begin : g logic [7:0] x; always_ff @(posedge clk) if (en) x <= d; assign q = x; end else begin : g logic [7:0] x; always_ff @(posedge clk) if (en) x <= d; pipe #(N-1) u(clk, en, x + 8'(N), q); end endmodule
module c_p_soc_1(input clk, input rst, input [15:0] a, input [7:0] b, input [3:0] c, output [3:0] o_y9, output [3:0] o_y13, output [3:0] o_l1, output [15:0] o_q6, output [11:0] o_y12, output [0:0] o_q8);
 logic [3:0] l1;
 logic signed [7:0] y2;
 logic [3:0] z3;
 logic [15:0] m5 [6];
 logic [15:0] q6 = 0;
 logic signed [2:0] i7;
 logic [0:0] q8;
 logic [3:0] y9;
 logic [1:0] rs10s = 0; wire rs10;
 logic [0:0] q11;
 logic [11:0] y12;
 logic [3:0] y13;
 logic [1:0] rs14s = 0; wire rs14;
 typedef enum logic [1:0] {st15A,st15B,st15C,st15D} st15t; st15t st15, st15x; logic [0:0] st15o;
 logic [1:0] rs16s = 0; wire rs16;
 logic [15:0] y17;
 logic [7:0] y18;
 logic [0:0] sel20 = 0;
 wire ck19;
 always_latch if (clk) l1 = a;
 task automatic f4(input logic [7:0] x, output logic [7:0] o1, inout logic [3:0] o2); o1 = x; for (int k = 0; k < 8; k++) begin if (x[k]) begin o2 = o2 + 1; continue; end if (k == 7) return; o1[7-k] = x[k] ^ o2[0]; end endtask
 always_comb begin z3 = 3; f4(8'd154, y2, z3); end
 assign i7 = ((~((3'd1 | b) ^ (z3 << 3)))) % 6;
 always_ff @(posedge clk) if (((z3 << 3) != ((y2[2] | y2) ^ (~b[4])))) m5[i7] <= { 2{((|y2) ? 8'(l1) : 8'(c))} };
 always_ff @(posedge clk) q6 <= m5[i7];
 always_ff @(posedge clk or posedge rst) if (rst) q8 <= 0; else if ((^z3)) q8 <= a[9:0];
 always_comb begin y9 = '0; case (((c[1] + {q8}) & z3) & 2'd3) 0: y9 = b[7:7]; 1, 2: y9 = q8; default: for (int i = 0; i < 4; i++) y9[i] = a[i % 4] ^ y9[(i + 3) % 4]; endcase end
 always_ff @(posedge clk or posedge rst) if (rst) rs10s <= 3; else rs10s <= {rs10s[0], 1'b0}; assign rs10 = rs10s[1];
 always_ff @(posedge clk) if ((b[4:2] >= y9[0])) q11 <= 1'(l1[3:2]);
 always_comb begin y12 = q6[10]; if (q6[0]) y12 = ({q8} - z3[2:2]); else if (z3[3]) y12[3] = (z3 != q6); end
 always_comb begin y13 = (b ^ {(y2 + 4'd14)}); if ((|y2)) y13 = y9; else if ((|a)) y13[3] = ({a[14:12]} < {4'd13}); end
 always_ff @(posedge clk or posedge rst) if (rst) rs14s <= 3; else rs14s <= {rs14s[0], 1'b0}; assign rs14 = rs14s[1];
 always_ff @(posedge clk or posedge rst) if (rst) st15 <= st15A; else st15 <= st15x;
 always_comb begin st15x = st15; st15o = 0; unique case (st15) st15A: if (y2[7]) st15x = st15B; st15B: begin st15o = 1; if (a[13]) st15x = st15C; else if ((q6[14:3] < (q8 + c[3]))) st15x = st15A; end st15C: st15x = (&a) ? st15D : st15C; st15D: {st15o, st15x} = {1'b1, st15A}; endcase end
 always_ff @(posedge clk or posedge rst) if (rst) rs16s <= 3; else rs16s <= {rs16s[0], 1'b0}; assign rs16 = rs16s[1];
 always_comb begin y17 = '0; case (2'(y2[6]) & 2'd3) 0: y17 = (~a); 1, 2: y17 = y13; default: for (int i = 0; i < 16; i++) y17[i] = c[i % 4] ^ y17[(i + 15) % 16]; endcase end
 always_comb begin y18 = 8'(({y2} + q6)); if ((|b)) y18 = ((q6 != (q6 >>> 0)) ? ((y2[5] + st15) ^ (y13 - y9)) : q6[13]); else if (st15[0]) y18[2] = (^z3); end
 always_ff @(negedge clk) sel20 <= a[14];
 assign ck19 = sel20 ? clk : clk;
 assign o_y9 = y9;
 assign o_y13 = y13;
 assign o_l1 = l1;
 assign o_q6 = q6;
 assign o_y12 = y12;
 assign o_q8 = q8;
endmodule
