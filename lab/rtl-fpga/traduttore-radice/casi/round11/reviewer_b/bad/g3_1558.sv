//C clk=2,clk2=4@1
module icg_n(input clk, input en, output gclk); reg q; always @(clk or en) if (clk) q <= en; assign gclk = clk | ~q; endmodule
module clkmux(input a, input b, input sel, input rst_n, output o); reg s0, s1; always @(negedge a or negedge rst_n) if (!rst_n) s0 <= 1; else s0 <= ~sel & ~s1; always @(negedge b or negedge rst_n) if (!rst_n) s1 <= 0; else s1 <= sel & ~s0; assign o = (a & s0) | (b & s1); endmodule
module rf #(parameter W = 8, N = 4)(input clk, input rst_n, input we, input [1:0] wa, input [W-1:0] wd, input [1:0] ra, output [W-1:0] rd); reg [W-1:0] m [N]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < N; i++) m[i] <= W'(i * 7); else if (we && wa != 0) m[wa] <= wd; assign rd = (we && wa == ra && ra != 0) ? wd : m[ra]; endmodule
module spi(input clk, input rst_n, input go, input [7:0] d, input miso, output reg sck, output mosi, output reg cs, output reg [7:0] rx); reg [7:0] sh; reg [3:0] n; assign mosi = sh[7]; always @(posedge clk or negedge rst_n) if (!rst_n) begin cs <= 1; sck <= 0; n <= 0; sh <= 0; end else if (cs) begin sck <= 0; if (go) begin cs <= 0; sh <= d; n <= 8; end end else begin sck <= ~sck; if (sck) begin sh <= sh << 1; n <= n - 1; if (n == 1) cs <= 1; end end always @(posedge sck or posedge cs) if (cs) rx <= 0; else rx <= {rx[6:0], miso}; endmodule
module gray(input clk, input rst_n, input en, output [3:0] g); reg [3:0] b; always @(posedge clk or negedge rst_n) if (!rst_n) b <= 0; else b <= b + en; assign g = b ^ (b >> 1); endmodule
module sr(input s, input r, output reg q); always @* if (r) q = 0; else if (s) q = 1; endmodule
module g3_1558(input clk, input clk2, input rst_n, input en, input sel, input [7:0] d, input [7:0] e, output [43:0] o);
 wire mck1; clkmux u_mck1(clk, clk, d[5], rst_n, mck1);
 wire sr2;
 sr u_sr2(en, ~rst_n, sr2);
 wire [3:0] gy3;
 gray u_gy3(clk, rst_n, sr2, gy3);
 wire [7:0] rq4;
 rf u_rq4(.clk(clk), .rst_n(rst_n), .we(sr2), .wa(e[1:0]), .wd(d), .ra(e[4:3]), .rd(rq4));
 wire gck5; icg_n u_gck5(clk2, sel, gck5);
 wire sck6;
 wire mo7;
 wire cs8;
 wire [7:0] rx9;
 spi u_sck6(mck1, rst_n, en, (rq4 & e), e[2], sck6, mo7, cs8, rx9);
 wire [7:0] rq10;
 rf u_rq10(.clk(gck5), .rst_n(rst_n), .we(d[5]), .wa(d[1:0]), .wd((rq4 ^ d)), .ra(d[4:3]), .rd(rq10));
 wire [3:0] gy11;
 gray u_gy11(gck5, rst_n, en, gy11);
 wire mck12; clkmux u_mck12(clk2, clk, cs8, rst_n, mck12);
 reg [7:0] acc13; always @(posedge mck1) acc13 <= acc13 ^ d;
 assign o = {sr2, gy3, rq4, sck6, mo7, cs8, rx9, rq10, gy11, acc13};
endmodule
