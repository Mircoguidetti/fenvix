module cbuf(input i, output o); assign o = i; endmodule
module fifo #(parameter W=8, D=4)(input clk, rst, push, pop, input [W-1:0] d, output [W-1:0] q, output full, empty); logic [W-1:0] m [D]; logic [$clog2(D):0] n; logic [$clog2(D)-1:0] w, r; assign full = n == D; assign empty = n == 0; assign q = empty ? '0 : m[r]; always_ff @(posedge clk or posedge rst) if (rst) begin n <= 0; w <= 0; r <= 0; end else begin if (push && !full) begin m[w] <= d; w <= w == D-1 ? '0 : w + 1'b1; end if (pop && !empty) r <= r == D-1 ? '0 : r + 1'b1; n <= n + (push && !full) - (pop && !empty); end endmodule
module pipe #(parameter N=2)(input clk, en, input [7:0] d, output [7:0] q); if (N == 1) begin : g logic [7:0] x; always_ff @(posedge clk) if (en) x <= d; assign q = x; end else begin : g logic [7:0] x; always_ff @(posedge clk) if (en) x <= d; pipe #(N-1) u(clk, en, x + 8'(N), q); end endmodule
module t(input clk, input rst, input [15:0] a, input [7:0] b, input [3:0] c, output [0:0] o_y7, output [7:0] o_q11, output [7:0] o_y14, output [7:0] o_y13, output [7:0] o_y3, output [11:0] o_y8);
 logic signed [3:0] l1;
 logic [3:0] l2;
 wire [7:0] y3;
 logic [7:0] q4 = 0;
 logic [7:0] t5 = 0;
 logic [1:0] rs6s = 0; wire rs6;
 logic [0:0] y7;
 logic signed [11:0] y8;
 logic [0:0] q9;
 logic [7:0] m10 [6];
 logic [7:0] q11 = 0;
 logic [2:0] i12;
 logic signed [7:0] y13;
 logic [7:0] y14;
 always_latch if (!clk) l1 = b[6:3];
 always_latch if (clk) l2 = (a[9] - l1[2:2]);
 fifo #(.W(8), .D(4)) f_y3(.clk(clk), .rst(rst), .push(l2[0]), .pop((|b)), .d(l2), .q(y3), .full(), .empty());
 always @(posedge clk) begin t5 = a[2]; if (y3[4]) t5 = t5 + 1; q4 <= t5 ^ q4; end
 always_ff @(posedge clk or posedge rst) if (rst) rs6s <= 3; else rs6s <= {rs6s[0], 1'b0}; assign rs6 = rs6s[1];
 always_comb begin y7 = '0; case (a[8:1] & 2'd3) 0: y7 = 1'd1; 1, 2: y7 = (((|l1) ? b : q4) - c[0]); default: for (int i = 0; i < 1; i++) y7[i] = c[i % 4] ^ y7[(i + 0) % 1]; endcase end
 always_comb begin y8 = '0; case ((b[7:7] >>> 1) & 2'd3) 0: y8 = (y3 ^ y3); 1, 2: y8 = (a + c); default: for (int i = 0; i < 12; i++) y8[i] = a[i % 4] ^ y8[(i + 11) % 12]; endcase end
 always_ff @(negedge clk or posedge rst) if (rst) q9 <= 1; else if (l2[0]) q9 <= q4;
 assign i12 = (q4) % 6;
 always_ff @(posedge clk) for (int k = 0; k < 1; k++) if (a[k%8]) m10[i12][8*k +: 8] <= a[15:8];
 always_ff @(posedge clk) q11 <= m10[i12];
 always_comb begin y13 = '0; case ({q4[7:6]} & 2'd3) 0: y13 = q11[5]; 1, 2: y13 = 8'((~b[1])); default: for (int i = 0; i < 8; i++) y13[i] = a[i % 4] ^ y13[(i + 7) % 8]; endcase end
 assign y14 = 8'({(y7 - b)});
 assign o_y7 = y7;
 assign o_q11 = q11;
 assign o_y14 = y14;
 assign o_y13 = y13;
 assign o_y3 = y3;
 assign o_y8 = y8;
endmodule
