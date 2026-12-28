module cbuf(input i, output o); assign o = i; endmodule
module fifo #(parameter W=8, D=4)(input clk, rst, push, pop, input [W-1:0] d, output [W-1:0] q, output full, empty); logic [W-1:0] m [D]; logic [$clog2(D):0] n; logic [$clog2(D)-1:0] w, r; assign full = n == D; assign empty = n == 0; assign q = empty ? '0 : m[r]; always_ff @(posedge clk or posedge rst) if (rst) begin n <= 0; w <= 0; r <= 0; end else begin if (push && !full) begin m[w] <= d; w <= w == D-1 ? '0 : w + 1'b1; end if (pop && !empty) r <= r == D-1 ? '0 : r + 1'b1; n <= n + (push && !full) - (pop && !empty); end endmodule
module pipe #(parameter N=2)(input clk, en, input [7:0] d, output [7:0] q); if (N == 1) begin : g logic [7:0] x; always_ff @(posedge clk) if (en) x <= d; assign q = x; end else begin : g logic [7:0] x; always_ff @(posedge clk) if (en) x <= d; pipe #(N-1) u(clk, en, x + 8'(N), q); end endmodule
module case_401100073(input clk, input clk2, input rst, input [15:0] a, input [7:0] b, input [3:0] c, output [15:0] o_q19, output [1:0] o_st1, output [69:0] o_q12, output [11:0] o_y14, output [15:0] o_q9, output [0:0] o_q15);
 typedef enum logic [1:0] {st1A,st1B,st1C,st1D} st1t; st1t st1, st1x; logic [0:0] st1o;
 logic ck2l; wire ck2;
 logic [71:0] m3 [8];
 logic [15:0] q4 = 0;
 logic signed [2:0] i5;
 logic [7:0] q6 = 48;
 logic [69:0] q7 = 48;
 logic [71:0] m8 [6];
 logic signed [15:0] q9;
 logic [2:0] i10;
 logic [1:0] rs11s = 0; wire rs11;
 logic [69:0] q12;
 wire ck13;
 logic signed [11:0] y14;
 logic [0:0] q15 = 1;
 logic ck16l; wire ck16;
 wire [7:0] y17;
 logic [15:0] m18 [8];
 logic [15:0] q19 = 0;
 logic [2:0] i20;
 logic [1:0] rs21s = 0; wire rs21;
 always_ff @(posedge clk or posedge rst) if (rst) st1 <= st1A; else st1 <= st1x;
 always_comb begin st1x = st1; st1o = 0; unique case (st1) st1A: if (b[6]) st1x = st1B; st1B: begin st1o = 1; if ((&b)) st1x = st1C; else if ((b[3] == (((b[1] >= b[0]) ? c[3] : b) | 4'(c[1])))) st1x = st1A; end st1C: st1x = (|a) ? st1D : st1C; st1D: {st1o, st1x} = {1'b1, st1A}; endcase end
 always_latch if (!clk2) ck2l = ({(~st1)} != ((^c) ? ((st1[1] == st1) ? st1[0] : a) : b)); assign ck2 = clk2 & ck2l;
 assign i5 = ((~(st1o + b)) + (3'(st1) ^ ((st1o >= c[3]) ? a : b))) & 7;
 always_ff @(posedge ck2) if ((&a)) m3[i5] <= { 9{(((st1o ^ a[15]) << 3) - a[15:14])} };
 always_ff @(posedge clk) q4 <= m3[i5];
 always_ff @(posedge ck2 or posedge rst) if (rst) q6 <= 56; else q6 <= ((&q4) ? 8'd234 : a);
 always_ff @(posedge ck2) q7 <= ((~st1o) & ((q4 != 4'd3) ? q4[11:4] : (c[0] | b)));
 assign i10 = (3'(((b ^ c) + q4[11]))) % 6;
 always_ff @(posedge ck2) for (int k = 0; k < 9; k++) if (b[k%8]) m8[i10][8*k +: 8] <= a[15:8];
 always_comb q9 = m8[i10][71:56];
 always_ff @(posedge ck2 or posedge rst) if (rst) rs11s <= 3; else rs11s <= {rs11s[0], 1'b0}; assign rs11 = rs11s[1];
 always_ff @(posedge clk) if (rst) q12 <= 4; else if ((q4[13:6] >= q9)) q12 <= (((q9[14] == b) ? q7 : (70'd244 & 70'd93)) >>> 3);
 assign ck13 = ~ck2;
 always_comb begin y14 = '0; case (((&a) ? q4 : ((st1 & 2'd0) - ((b[1] < a) ? 2'd3 : q7))) & 2'd3) 0: y14 = {((st1 + q9) - (st1[1] ? st1o[0] : 12'd150))}; 1, 2: y14 = a[14:12]; default: for (int i = 0; i < 12; i++) y14[i] = b[i % 4] ^ y14[(i + 11) % 12]; endcase end
 always_ff @(posedge ck13) q15 <= (((^q7) ? (q6[7] >>> 0) : 1'd0) ^ st1o[0]);
 always_latch if (!ck2) ck16l = (q4 >= 4'd1); assign ck16 = ck2 & ck16l;
 fifo #(.W(8), .D(2)) f_y17(.clk(ck13), .rst(rs11), .push((b == q7)), .pop((|q15)), .d(a), .q(y17), .full(), .empty());
 assign i20 = (3'({c}) >>> 4) & 7;
 always_ff @(posedge ck16) for (int k = 0; k < 2; k++) if (a[k%8]) m18[i20][8*k +: 8] <= a[8:1];
 always_ff @(posedge ck2) q19 <= m18[i20];
 always_ff @(posedge ck16 or posedge rst) if (rst) rs21s <= 3; else rs21s <= {rs21s[0], 1'b0}; assign rs21 = rs21s[1];
 assign o_q19 = q19;
 assign o_st1 = st1;
 assign o_q12 = q12;
 assign o_y14 = y14;
 assign o_q9 = q9;
 assign o_q15 = q15;
endmodule
