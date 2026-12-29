module cbuf(input i, output o); assign o = i; endmodule
module fifo #(parameter W=8, D=4)(input clk, rst, push, pop, input [W-1:0] d, output [W-1:0] q, output full, empty); logic [W-1:0] m [D]; logic [$clog2(D):0] n; logic [$clog2(D)-1:0] w, r; assign full = n == D; assign empty = n == 0; assign q = empty ? '0 : m[r]; always_ff @(posedge clk or posedge rst) if (rst) begin n <= 0; w <= 0; r <= 0; end else begin if (push && !full) begin m[w] <= d; w <= w == D-1 ? '0 : w + 1'b1; end if (pop && !empty) r <= r == D-1 ? '0 : r + 1'b1; n <= n + (push && !full) - (pop && !empty); end endmodule
module pipe #(parameter N=2)(input clk, en, input [7:0] d, output [7:0] q); if (N == 1) begin : g logic [7:0] x; always_ff @(posedge clk) if (en) x <= d; assign q = x; end else begin : g logic [7:0] x; always_ff @(posedge clk) if (en) x <= d; pipe #(N-1) u(clk, en, x + 8'(N), q); end endmodule
module case_431100740(input clk, input clk2, input rst, input [15:0] a, input [7:0] b, input [3:0] c, output [7:0] o_y5, output [11:0] o_y15, output [69:0] o_q18, output [1:0] o_st16, output [7:0] o_q4, output [7:0] o_y8);
 logic [15:0] m1 [8];
 logic signed [15:0] q2 = 0;
 logic [2:0] i3;
 logic [7:0] q4;
 logic [7:0] y5;
 logic [3:0] z6;
 wire [7:0] y8;
 logic [15:0] q9;
 wire [7:0] y10;
 logic [11:0] y11;
 logic signed [7:0] y12;
 wire ck13;
 logic signed [69:0] q14 = 15;
 logic [11:0] y15;
 typedef enum logic [1:0] {st16A,st16B,st16C,st16D} st16t; st16t st16, st16x; logic [0:0] st16o;
 logic [32:0] y17;
 logic [69:0] q18 = 31;
 logic [2:0] ck19n = 0; logic ck19 = 0;
 assign i3 = (~{a}) & 7;
 always_ff @(posedge clk2) if ((|b)) m1[i3] <= { 2{b[2]} };
 always_ff @(posedge clk) q2 <= m1[i3];
 always_ff @(posedge clk2) q4 <= c[1:1];
 task automatic f7(input logic [7:0] x, output logic [7:0] o1, inout logic [3:0] o2); o1 = x; for (int k = 0; k < 8; k++) begin if (x[k]) begin o2 = o2 + 1; continue; end if (k == 1) return; o1[7-k] = x[k] ^ o2[0]; end endtask
 always_comb begin z6 = 0; f7(c[1], y5, z6); end
 pipe #(.N(2)) p_y8(.clk(clk2), .en(((~z6[1:1]) != {c[2]})), .d((q4[5] & q4)), .q(y8));
 always_ff @(posedge clk) if (rst) q9 <= 42; else if ((q4 < q4[2:0])) q9 <= q4;
 fifo #(.W(8), .D(4)) f_y10(.clk(clk), .rst(rst), .push(q4[5]), .pop((&a)), .d(((c & a) & q4[7:4])), .q(y10), .full(), .empty());
 assign y11 = z6[2];
 always_comb begin y12 = '0; case ({2'(z6)} & 2'd3) 0: y12 = q2[2]; 1, 2: y12 = (((&y11) ? q2[3] : (q4 - c)) & y8); default: for (int i = 0; i < 8; i++) y12[i] = a[i % 4] ^ y12[(i + 7) % 8]; endcase end
 assign ck13 = ~clk;
 always_ff @(negedge ck13) if (y5[4]) q14 <= y8[5:1];
 assign y15 = b;
 always_ff @(posedge ck13 or posedge rst) if (rst) st16 <= st16A; else st16 <= st16x;
 always_comb begin st16x = st16; st16o = 0; unique case (st16) st16A: if (y12[2]) st16x = st16B; st16B: begin st16o = 1; if ((&q4)) st16x = st16C; else if ((|y5)) st16x = st16A; end st16C: st16x = ({(y15[7] ^ q14)} < ({q14} >>> 2)) ? st16D : st16C; st16D: {st16o, st16x} = {1'b1, st16A}; endcase end
 always_comb begin y17 = '0; case ((2'd2 + ((st16 < y10[4]) ? 2'd3 : 2'd0)) & 2'd3) 0: y17 = (((^q2) ? st16 : (b >> 4)) << 4); 1, 2: y17 = 33'd158; default: for (int i = 0; i < 33; i++) y17[i] = a[i % 4] ^ y17[(i + 32) % 33]; endcase end
 always_ff @(negedge clk or posedge rst) if (rst) q18 <= 13; else if ((y8 >= y5)) q18 <= (y17[12] ^ ((70'd40 - 70'd7) + ((c != q2) ? y11 : c[1])));
 always_ff @(posedge ck13) if (ck19n == 5) begin ck19n <= 0; ck19 <= ~ck19; end else ck19n <= ck19n + 1;
 assign o_y5 = y5;
 assign o_y15 = y15;
 assign o_q18 = q18;
 assign o_st16 = st16;
 assign o_q4 = q4;
 assign o_y8 = y8;
endmodule
