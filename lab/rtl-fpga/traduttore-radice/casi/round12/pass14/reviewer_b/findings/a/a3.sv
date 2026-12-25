module t_fifo #(parameter D = 6, W = 9)(input wclk, rclk, wrst_n, rrst_n, input we, re, input [W-1:0] d, output logic [W-1:0] q, output logic full, empty); //CLK wclk=2,rclk=6@1
localparam A = $clog2(D+2); logic [W-1:0] m [2**A]; logic [A:0] wp, rp, wg, rg, w1, w2, r1, r2;
function automatic [A:0] g2b(input [A:0] g); g2b[A] = g[A]; for (int i = A-1; i >= 0; i--) g2b[i] = g2b[i+1] ^ g[i]; endfunction
always_ff @(posedge wclk or negedge wrst_n) if (!wrst_n) begin wp <= 0; {r2, r1} <= 0; wg <= 0; end else begin {r2, r1} <= {r1, rg}; if (we && !full) begin m[wp[A-1:0]] <= d; wp <= wp + 1; wg <= (wp + 1) ^ ((wp + 1) >> 1); end end
always_ff @(posedge rclk or negedge rrst_n) if (!rrst_n) begin rp <= 0; {w2, w1} <= 0; rg <= 0; end else begin {w2, w1} <= {w1, wg}; if (re && !empty) begin rp <= rp + 1; rg <= (rp + 1'b1) ^ ((rp + 1'b1) >> 1); end end
assign q = m[rp[A-1:0]]; assign empty = rg == w2; assign full = wp - g2b(r2) == 2**A; endmodule
module t_spi(input clk, rst, input [7:0] tx, input go, miso, output logic sclk, mosi, cs, output logic [7:0] rx, output logic done); //CLK clk=2
logic [3:0] n; logic [7:0] sh; logic [1:0] dv; wire tick = &dv;
always @(posedge clk) if (rst) begin cs <= 1; sclk <= 0; n <= 0; done <= 0; dv <= 0; end else begin done <= 0; dv <= dv + 1'd1; if (cs) begin if (go) begin cs <= 0; sh <= tx; n <= 8; dv <= 0; end end else if (tick) begin sclk <= ~sclk; if (sclk) begin sh <= {sh[6:0], miso}; if (n == 1) begin cs <= 1; rx <= {sh[6:0], miso}; done <= 1; end n <= n - 1; end end end
assign mosi = sh[7]; endmodule
module t_wbuf(input clk, input [2:0] wa, input [3:0] be, input [31:0] wd, input we, input [2:0] ra, rb, output logic [31:0] a, b); //CLK clk=2
(* ram_style = "block" *) reg [31:0] r [7:0]; integer k; initial for (k = 0; k < 8; k = k + 1) r[k] = 0;
genvar g; generate for (g = 0; g < 4; g = g + 1) begin : by always @(posedge clk) if (we & be[g]) r[wa][g*8 +: 8] <= wd[g*8 +: 8]; end endgenerate
wire byp = we && wa == ra; always @(posedge clk) a <= byp ? {be[3] ? wd[31:24] : r[ra][31:24], be[2] ? wd[23:16] : r[ra][23:16], be[1] ? wd[15:8] : r[ra][15:8], be[0] ? wd[7:0] : r[ra][7:0]} : r[ra]; assign b = r[rb]; endmodule
module t_cg(input clk, input en, te, input [7:0] d, output reg [7:0] q, output reg [7:0] p); //CLK clk=2
reg l; always @(clk or en or te) if (!clk) l = en | te; wire g = clk & l; always @(posedge g) q <= d; wire g2; icg u(.CP(g), .E(d[0]), .Q(g2)); always @(posedge g2) p <= q; endmodule
module icg(input CP, E, output Q); reg l; always_latch if (~CP) l <= E; assign Q = CP & l; endmodule
module t_div(input clk, input rst_n, output reg [3:0] c1, c2, output d3); //CLK clk=2
reg q1, q2, q3; always @(posedge clk or negedge rst_n) if (!rst_n) q1 <= 0; else q1 <= ~q1; always @(posedge q1 or negedge rst_n) if (!rst_n) q2 <= 0; else q2 <= ~q2; always @(posedge q2 or negedge rst_n) if (!rst_n) c1 <= 0; else c1 <= c1 + 1;
reg [1:0] n; always @(posedge clk or negedge rst_n) if (!rst_n) n <= 0; else n <= n == 2 ? 0 : n + 1; reg h; always @(negedge clk) h <= n == 1; assign d3 = h | n == 2; always @(posedge d3) c2 <= c2 + 1; endmodule
module t_lfsr(input clk, input [63:0] d, input v, output [31:0] crc); //CLK clk=2
logic [31:0] c = '1; function automatic [31:0] nx(input [31:0] c, input [63:0] d); nx = c; for (int i = 63; i >= 0; i--) nx = {nx[30:0], 1'b0} ^ ({32{nx[31] ^ d[i]}} & 32'h04C11DB7); endfunction always_ff @(posedge clk) if (v) c <= nx(c, d); assign crc = ~{<<{c}}; endmodule
module t_cic(input clk, input signed [7:0] x, output logic signed [19:0] y); //CLK clk=2
logic signed [19:0] i [3], c [3], z [3]; logic [2:0] n; always_ff @(posedge clk) begin n <= n + 1; i[0] <= i[0] + x; for (int k = 1; k < 3; k++) i[k] <= i[k] + i[k-1]; if (&n) begin z[0] <= i[2]; c[0] <= i[2] - z[0]; for (int k = 1; k < 3; k++) begin z[k] <= c[k-1]; c[k] <= c[k-1] - z[k]; end end end assign y = c[2] >>> 2; endmodule
module t_booth(input clk, input signed [16:0] a, b, output logic signed [33:0] p); //CLK clk=2
logic signed [33:0] s; always_comb begin s = '0; for (int i = 0; i < 17; i += 2) begin automatic logic [2:0] t = i == 0 ? {b[1:0], 1'b0} : {i == 16 ? b[16] : b[i+1], b[i], b[i-1]}; unique case (t) 3'd0, 3'd7: ; 3'd1, 3'd2: s += 34'(a) <<< i; 3'd3: s += 34'(a) <<< (i+1); 3'd4: s -= 34'(a) <<< (i+1); default: s -= 34'(a) <<< i; endcase end end always_ff @(posedge clk) p <= s; endmodule
module t_vend(input clk, input [1:0] c, output reg o, output reg [2:0] ch); //CLK clk=2
reg [2:0] s = 0; always @(posedge clk) begin : b reg [3:0] t; t = s + c; o = 0; ch = 0; if (t >= 5) begin o = 1; ch = t - 5; t = 0; end s = t; end endmodule
module t_rot(input [31:0] a, input [4:0] s, input [1:0] m, output logic [31:0] y); 
always_comb begin y = a; for (int k = 0; k < 5; k++) if (s[k]) case (m) 0: y = y << (1 << k); 1: y = y >> (1 << k); 2: y = $signed(y) >>> (1 << k); 3: y = (y >> (1 << k)) | (y << (32 - (1 << k))); endcase end endmodule
