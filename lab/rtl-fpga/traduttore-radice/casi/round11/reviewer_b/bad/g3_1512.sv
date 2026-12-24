//C clk=2
module ff_sync #(parameter N = 2, parameter R = 1'b0)(input clk, input rst_n, input d, output q); (* ASYNC_REG = "TRUE" *) reg [N-1:0] s; always @(posedge clk or negedge rst_n) if (!rst_n) s <= {N{R}}; else s <= {s[N-2:0], d}; assign q = s[N-1]; endmodule
module rst_sync(input clk, input arst_n, input test, output rst_n); reg a, b; always @(posedge clk or negedge arst_n) if (~arst_n) {b, a} <= 2'b00; else {b, a} <= {a, 1'b1}; assign rst_n = test ? arst_n : b; endmodule
module icg_n(input clk, input en, output gclk); reg q; always @(clk or en) if (clk) q <= en; assign gclk = clk | ~q; endmodule
module clkdiv_b(input clk, input rst_n, output o); reg [1:0] c = 0; always @(posedge clk or negedge rst_n) if (!rst_n) c = 0; else c = c + 1; assign o = c[1]; endmodule
module fifo #(parameter W = 8, A = 2)(input clk, input rst_n, input push, input [W-1:0] d, input pop, output [W-1:0] q, output full, output empty); reg [W-1:0] mem [0:(1<<A)-1]; reg [A:0] w, r; assign empty = w == r; assign full = w == {~r[A], r[A-1:0]}; always @(posedge clk) if (push && !full) mem[w[A-1:0]] <= d; always @(posedge clk or negedge rst_n) if (!rst_n) begin w <= 0; r <= 0; end else begin w <= w + (push && !full); r <= r + (pop && !empty); end assign q = mem[r[A-1:0]]; endmodule
module rf #(parameter W = 8, N = 4)(input clk, input rst_n, input we, input [1:0] wa, input [W-1:0] wd, input [1:0] ra, output [W-1:0] rd); reg [W-1:0] m [N]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < N; i++) m[i] <= W'(i * 7); else if (we && wa != 0) m[wa] <= wd; assign rd = (we && wa == ra && ra != 0) ? wd : m[ra]; endmodule
module fsm(input clk, input rst_n, input go, input stop, input [1:0] k, output reg busy, output reg [2:0] st, output reg pulse); localparam I = 3'd0, A = 3'd1, B = 3'd3, C = 3'd7; reg [2:0] n; always @* begin n = st; pulse = 1'b0; case (st) I: if (go) n = A; A: begin if (k == 2'd2) n = B; else if (stop) n = I; end B: begin pulse = 1'b1; n = C; end C: if (stop | &k) n = I; default: n = I; endcase end always @(posedge clk or negedge rst_n) if (!rst_n) begin st <= I; busy <= 0; end else begin st <= n; busy <= n != I; end endmodule
module spi(input clk, input rst_n, input go, input [7:0] d, input miso, output reg sck, output mosi, output reg cs, output reg [7:0] rx); reg [7:0] sh; reg [3:0] n; assign mosi = sh[7]; always @(posedge clk or negedge rst_n) if (!rst_n) begin cs <= 1; sck <= 0; n <= 0; sh <= 0; end else if (cs) begin sck <= 0; if (go) begin cs <= 0; sh <= d; n <= 8; end end else begin sck <= ~sck; if (sck) begin sh <= sh << 1; n <= n - 1; if (n == 1) cs <= 1; end end always @(posedge sck or posedge cs) if (cs) rx <= 0; else rx <= {rx[6:0], miso}; endmodule
module ripple #(parameter N = 3)(input clk, input rst_n, output [N-1:0] q); wire [N:0] c; assign c[0] = clk; for (genvar i = 0; i < N; i++) begin : b reg t; always @(posedge c[i] or negedge rst_n) if (!rst_n) t <= 0; else t <= ~t; assign c[i+1] = ~t; assign q[i] = t; end endmodule
module sr(input s, input r, output reg q); always @* if (r) q = 0; else if (s) q = 1; endmodule
module g3_1512(input clk, input rst_n, input en, input sel, input [7:0] d, input [7:0] e, output [48:0] o);
 wire dck1;
 clkdiv_b u_dck1(clk, rst_n, dck1);
 wire gck2; icg_n u_gck2(dck1, d[5], gck2);
 wire bz3;
 wire [2:0] st4;
 wire pl5;
 fsm u_bz3(clk, rst_n, en, ~dck1, d[1:0], bz3, st4, pl5);
 wire [2:0] rp6;
 ripple u_rp6(clk, rst_n, rp6);
 wire sck7;
 wire mo8;
 wire cs9;
 wire [7:0] rx10;
 spi u_sck7(clk, rst_n, pl5, d, rp6[2], sck7, mo8, cs9, rx10);
 wire [7:0] fq11;
 wire ff12;
 wire fe13;
 fifo #(8, 1) u_fq11(clk, rst_n, ~pl5, (rx10 & d), sck7, fq11, ff12, fe13);
 wire rn14;
 rst_sync u_rn14(clk, rst_n, sck7, rn14);
 wire sy15;
 ff_sync #(2, 1'b0) u_sy15(clk, rst_n, bz3, sy15);
 wire sr16;
 sr u_sr16(dck1, bz3, sr16);
 wire [7:0] rq17;
 rf u_rq17(.clk(clk), .rst_n(rn14), .we(rn14), .wa(e[1:0]), .wd((d + fq11)), .ra(fq11[4:3]), .rd(rq17));
 reg [7:0] acc18; always @(posedge clk) acc18 <= acc18 ^ (rx10 - rx10);
 assign o = {dck1, bz3, st4, pl5, rp6, sck7, mo8, cs9, rx10, fq11, ff12, fe13, rn14, sy15, sr16, rq17, acc18};
endmodule
