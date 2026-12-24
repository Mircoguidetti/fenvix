module case_7004411_u0_c0 #(parameter integer P0 = 16'sh4ec3, parameter signed P1 = 16'h1d11) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic integer f(input integer a, input integer b); integer s, i; begin s = 0; unique if ((a & 1) == 1) s = 1; else if ((b & 1) == 1) s = 2; else s = 4; f = s; end endfunction
  localparam L0 = P1;
  localparam shortreal L1 = L0;
  localparam shortint L2 = (L0 && (P0 < P1));
  localparam W = (int'(L1) & 7) + 1;
  wire [15:0] g;
  generate if (L0) assign g = d + 1; else assign g = ~d; endgenerate
  reg [W-1:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= {2{int'(L1)}} ^ d; z <= d * P0; end
  assign y = {$signed(d) < P0} + g;
  assign v = q + (z << 4);
endmodule
module case_7004411_u0(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y0_1, output [40:0] v0_1, output reg [7:0] r0, output reg [7:0] r1, output reg [7:0] r2, output reg [4:0] r3); // verilator no_inline_module

  case_7004411_u0_c0 u0_0(clk, a, d, y0_0, v0_0); defparam u0_0.P0 = 2'h2;
  case_7004411_u0_c0 u0_1(clk, a, e, y0_1, v0_1); defparam u0_1.P0 = 2; defparam u0_1.P1 = 33'sh1cfdf9305;
  always @(posedge clk) begin
    r0 <= (d + 8'd0) / (1'b1 ? e : 8'd3);
    r1 <= {a, (d / 8'd1) / d[7:0]};
    r2 <= ((e / 8'd1) / (e + 8'd0)) + e;
    r3 <= ((1'b1 ? e : 8'd3) / e) + e;
  end
endmodule

module case_7004411_u1(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [4:0] p);
  reg f1 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) f1 <= 1; else f1 <= (~sel);
  wire [5:0] w2 = e;
  wire [5:0] w3 = (w2 | 6'd0);
  wire gclk4 = clk2 & en;
  reg f6 = 0; always @(negedge clk) f6 <= (~sel);
  wire [5:0] w7 = d;
  reg [5:0] q8;
  always @(posedge clk) if (w7[1]) q8 <= (e - 6'd0); else q8 <= (w2 - 6'h2a);
  wire mclk9 = f6 ? clk : clk;
  reg f10 = 1; always @(posedge gclk4) f10 <= (~f6);
  reg [5:0] q11;
  always @(posedge gclk4) q11 <= (q11 - 6'd0);
  assign o = {w2, w3, w7, q8, q11}; assign p = {en, sel, f1, f6, f10};
endmodule

module case_7004411_u2_c2 #(parameter P = 14, parameter W = 8) (input clk, input signed [W-1:0] x, input signed [32:0] y, output reg signed [33:0] o);
  always @(posedge clk) o <= x + P;
endmodule
module case_7004411_u2(input clk, input rst, input rst_n, input [0:0] a, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [31:0] g, output reg [32:0] q0, output reg signed [32:0] q1, output reg signed [19:0] q2, output reg signed [2:0] q3);
  reg [15:0] r0 = 16'd33165;
  always @(posedge clk) if (rst) r0 <= 16'd56334; else begin r0[13:0] <= ^(e); if (a) r0[15:14] <= (b | g[12:7]); end
  always @(posedge clk) q0 <= r0;
  typedef enum logic [2:0] {S1A = 5, S1B = 6, S1C = 0, S1D = 1} t1; t1 s1, n1;
  always_comb begin n1 = s1; case (s1) S1D: if ((({b, b} == a) << 5)) n1 = S1B; else n1 = S1B; S1A: if (((a + b[1:0]) >>> 2)) n1 = S1B; S1B: if (((b < b) == (e[5:3] ^ 5'sd12))) n1 = S1D; S1C: if (((-3 << 3) | (g >>> 3))) n1 = S1B; else n1 = S1D; default: n1 = S1A; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) s1 <= S1B; else s1 <= n1;
  always_ff @(posedge clk) q1 <= s1 == S1A ? ((c ? -2 : 3) ? (e[1:1] >> 3) : (a + d)) : s1;
  wire [33:0] w2; case_7004411_u2_c2 #(.W(2), .P(4)) u2 (.clk(clk), .x(^((g - g))), .y(g), .o(w2));
  always @(posedge clk) q2 <= w2;
  typedef enum logic [2:0] {S3A = 7, S3B = 0, S3C = 2, S3D = 3} t3; t3 s3, n3;
  always_comb begin n3 = s3; case (s3) S3B: if ((&(b) + (a + d[6:0]))) n3 = S3B; S3A: if ((d < (f ? d : d[6:3]))) n3 = S3B; else n3 = S3D; S3C: if (a) n3 = S3A; S3D: if (c) n3 = S3A; default: ; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) s3 <= S3D; else s3 <= n3;
  always_ff @(posedge clk) q3 <= s3 == S3C ? ((g[28:0] ? e : a) << 4) : s3;
endmodule

module case_7004411(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [340:0] o);
  wire [23:0] bus0 = {d, e};
  wire [40:0] w0_y0_0;
  wire [40:0] w0_v0_0;
  wire [40:0] w0_y0_1;
  wire [40:0] w0_v0_1;
  wire [7:0] w0_r0;
  wire [7:0] w0_r1;
  wire [7:0] w0_r2;
  wire [4:0] w0_r3;
  case_7004411_u0 u0(.clk(clk2), .a(bus0[12:12]), .d(bus0[20:13] ^ {d, e}), .e(bus0[14:7]), .y0_0(w0_y0_0), .v0_0(w0_v0_0), .y0_1(w0_y0_1), .v0_1(w0_v0_1), .r0(w0_r0), .r1(w0_r1), .r2(w0_r2), .r3(w0_r3));
  wire [216:0] bus1 = {w0_y0_0, w0_v0_0, w0_y0_1, w0_v0_1, w0_r0, w0_r1, w0_r2, w0_r3, bus0};
  wire [29:0] w1_o;
  wire [4:0] w1_p;
  case_7004411_u1 u1(.clk(clk2), .clk2(clk), .rst_n(rst_n), .en(bus1[156:156]), .sel(bus1[214:214] ^ {d, e}), .d(bus1[84:79] ^ {d, e}), .e(bus1[108:103]), .o(w1_o), .p(w1_p));
  wire [251:0] bus2 = {w1_o, w1_p, bus1};
  wire [32:0] w2_q0;
  wire [32:0] w2_q1;
  wire [19:0] w2_q2;
  wire [2:0] w2_q3;
  case_7004411_u2 u2(.clk(clk2), .rst(~rst_n), .rst_n(bus2[9]), .a(bus2[135:135] ^ {d, e}), .b(bus2[185:182] ^ {d, e}), .c(bus2[71:68] ^ {d, e}), .d(bus2[47:40]), .e(bus2[245:238]), .f(bus2[45:33] ^ {d, e}), .g(bus2[172:141]), .q0(w2_q0), .q1(w2_q1), .q2(w2_q2), .q3(w2_q3));
  assign o = {w2_q0, w2_q1, w2_q2, w2_q3, bus2};
endmodule
