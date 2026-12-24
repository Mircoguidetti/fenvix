//C clk=2
module icg(input clk, input en, input te, output gclk); reg q; always_latch if (~clk) q = en | te; assign gclk = clk & q; endmodule
module icg_n(input clk, input en, output gclk); reg q; always @(clk or en) if (clk) q <= en; assign gclk = clk | ~q; endmodule
module clkdiv_b(input clk, input rst_n, output o); reg [1:0] c = 0; always @(posedge clk or negedge rst_n) if (!rst_n) c = 0; else c = c + 1; assign o = c[1]; endmodule
module rf #(parameter W = 8, N = 4)(input clk, input rst_n, input we, input [1:0] wa, input [W-1:0] wd, input [1:0] ra, output [W-1:0] rd); reg [W-1:0] m [N]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < N; i++) m[i] <= W'(i * 7); else if (we && wa != 0) m[wa] <= wd; assign rd = (we && wa == ra && ra != 0) ? wd : m[ra]; endmodule
module fsm(input clk, input rst_n, input go, input stop, input [1:0] k, output reg busy, output reg [2:0] st, output reg pulse); localparam I = 3'd0, A = 3'd1, B = 3'd3, C = 3'd7; reg [2:0] n; always @* begin n = st; pulse = 1'b0; case (st) I: if (go) n = A; A: begin if (k == 2'd2) n = B; else if (stop) n = I; end B: begin pulse = 1'b1; n = C; end C: if (stop | &k) n = I; default: n = I; endcase end always @(posedge clk or negedge rst_n) if (!rst_n) begin st <= I; busy <= 0; end else begin st <= n; busy <= n != I; end endmodule
module spi(input clk, input rst_n, input go, input [7:0] d, input miso, output reg sck, output mosi, output reg cs, output reg [7:0] rx); reg [7:0] sh; reg [3:0] n; assign mosi = sh[7]; always @(posedge clk or negedge rst_n) if (!rst_n) begin cs <= 1; sck <= 0; n <= 0; sh <= 0; end else if (cs) begin sck <= 0; if (go) begin cs <= 0; sh <= d; n <= 8; end end else begin sck <= ~sck; if (sck) begin sh <= sh << 1; n <= n - 1; if (n == 1) cs <= 1; end end always @(posedge sck or posedge cs) if (cs) rx <= 0; else rx <= {rx[6:0], miso}; endmodule
module timer(input clk, input rst_n, input ld, input [7:0] v, output reg irq, output [7:0] c); reg [7:0] t; always @(posedge clk or negedge rst_n) if (!rst_n) begin t <= 8'hff; irq <= 0; end else if (ld) begin t <= v; irq <= 0; end else if (t != 0) begin t <= t - 1; irq <= t == 1; end assign c = t; endmodule
module ripple #(parameter N = 3)(input clk, input rst_n, output [N-1:0] q); wire [N:0] c; assign c[0] = clk; for (genvar i = 0; i < N; i++) begin : b reg t; always @(posedge c[i] or negedge rst_n) if (!rst_n) t <= 0; else t <= ~t; assign c[i+1] = ~t; assign q[i] = t; end endmodule
module ddr_out(input clk, input rst_n, input [1:0] d, output q); reg a, b; always @(posedge clk or negedge rst_n) if (!rst_n) a <= 0; else a <= d[0] ^ b; always @(negedge clk or negedge rst_n) if (!rst_n) b <= 0; else b <= d[1] ^ a; assign q = a ^ b; endmodule
module g3_1203(input clk, input rst_n, input en, input sel, input [7:0] d, input [7:0] e, output [45:0] o);
 wire gck1; icg_n u_gck1(clk, d[0], gck1);
 wire [2:0] rp2;
 ripple u_rp2(gck1, rst_n, rp2);
 wire sck3;
 wire mo4;
 wire cs5;
 wire [7:0] rx6;
 spi u_sck3(clk, rst_n, d[5], d, rp2[2], sck3, mo4, cs5, rx6);
 wire dck7;
 clkdiv_b u_dck7(clk, rst_n, dck7);
 wire [7:0] rq8;
 rf u_rq8(.clk(clk), .rst_n(rst_n), .we(mo4), .wa(d[1:0]), .wd(d), .ra(d[4:3]), .rd(rq8));
 wire gck9; icg_n u_gck9(dck7, rp2[2], gck9);
 wire irq10;
 wire [7:0] tc11;
 timer u_irq10(gck9, rst_n, en, d, irq10, tc11);
 wire bz12;
 wire [2:0] st13;
 wire pl14;
 fsm u_bz12(gck1, rst_n, d[5], d[0], tc11[1:0], bz12, st13, pl14);
 wire dd15;
 ddr_out u_dd15(dck7, rst_n, {sel, e[2]}, dd15);
 wire gck16; icg u_gck16(.clk(dck7), .en(en & irq10), .te(dd15), .gclk(gck16));
 reg [7:0] acc17; always @(posedge clk) acc17 <= acc17 ^ tc11;
 assign o = {rp2, sck3, mo4, cs5, rx6, dck7, rq8, irq10, tc11, bz12, st13, pl14, dd15, acc17};
endmodule
