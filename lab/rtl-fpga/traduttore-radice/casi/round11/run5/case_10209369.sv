interface Mu5(input c, input [5:0] x);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'h2a; end
endinterface
module case_10209369_u0(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [2:0] p);
  reg [5:0] q1;
  always_ff @(posedge clk iff sel) q1 <= (en ? q1 : e);
  reg [5:0] ram2 [0:3]; wire [2:0] ram2_a = e; wire [2:0] ram2_b = (q1 ^ 6'd0); wire [5:0] ram2_d = (d + e); wire [5:0] ram2_e = (sel ? q1 : e); reg [5:0] rd3;
  integer ram2_ia; always @(posedge clk2) begin if (e[3]) for (ram2_ia = 0; ram2_ia < 3; ram2_ia = ram2_ia + 1) if (q1[ram2_ia]) ram2[ram2_a][ram2_ia * 2 +: 2] <= ram2_d[ram2_ia * 2 +: 2]; rd3 <= ram2[ram2_a]; end
  integer ram2_ib; always @(posedge clk) begin if (sel) for (ram2_ib = 0; ram2_ib < 3; ram2_ib = ram2_ib + 1) if (e[ram2_ib]) ram2[ram2_b][ram2_ib * 2 +: 2] <= ram2_e[ram2_ib * 2 +: 2]; end
  reg [5:0] q4;
  always @(posedge clk or negedge rst_n) if (!rst_n) q4 <= 6'd63; else if (sel) q4 <= (e & 6'd0); else q4 <= q4;
  Mu5 u5(.c(clk2), .x(rd3)); wire [5:0] u5_y = u5.q; wire u5_k = u5.n[1];
  reg [5:0] q6 = 6'h2a;
  always_ff @(negedge clk iff (~sel)) if (sel) q6 <= (en ? rd3 : q1);
  reg [5:0] q7;
  always @(posedge clk) q7 <= q1;
  assign o = {q1, rd3, q4, u5_y, q6, q7}; assign p = {en, sel, u5_k};
endmodule

module case_10209369_u1(input clk, input [0:0] a1, input [2:0] a3, input [4:0] a5, input [7:0] a8, input [32:0] a33, input signed [0:0] s1, input signed [2:0] s3, input signed [4:0] s5, input signed [7:0] s8, input signed [32:0] s33, output reg [32:0] q0, output reg [2:0] q1, output reg signed [39:0] q2, output reg [32:0] q3, output reg signed [10:0] q4, output reg [32:0] q5);
  localparam P0 = '1;
  localparam [0:0] P1 = (33'sh19f839a3f ~^ ((P0 + 16'd0) ^ (16'b11x1x1001001x1xx % P0)));
  localparam [2:0] P2 = (1'sd0 / (6'sd0 % (P1 % 1'sd0)));
  always @(posedge clk) begin
    case (s33) shortint'(16'sh9c19): q0 <= s5; (3'sb000 ? P1 : 32'h4e4672c4): q0 <= (+((3'h4 && 2'sh1)) && 1'sh1); default: q0 <= 29; endcase
    if (((P1 <= 4'ha) / (P1 << 4'sd0))) q1 <= s5; else q1 <= ((P2 >> '0) == (P0 << 16'sh83a4));
    q2 <= a8 != ((5'h4 - ((32'sh6c91b457 ? 4'sd0 : P2) - (8'sh8 !== P2))) ? ((P1 + (5'hb % 32'd0)) <<< 8) : $signed(P0));
    q3 <= 93;
    q4 <= s5 <= '0;
    q5 <= (((1'h0 >>> 0) / (('0 ^ P1) ^ &(8'hf9))) + 8'ha7);
  end
endmodule

module case_10209369(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [368:0] o);
  reg open; always @* if (!clk) open = en; wire gate = clk & open;
  wire [23:0] bus0 = {d, e};
  wire [35:0] w0_o;
  wire [2:0] w0_p;
  case_10209369_u0 u0(.clk(clk), .clk2(clk), .rst_n(bus0[10]), .en(bus0[22:22]), .sel(bus0[20:20]), .d(bus0[6:1]), .e(bus0[14:9] ^ {d, e}), .o(w0_o), .p(w0_p));
  wire [62:0] bus1 = {w0_o, w0_p, bus0};
  wire [32:0] w1_q0;
  wire [2:0] w1_q1;
  wire [39:0] w1_q2;
  wire [32:0] w1_q3;
  wire [10:0] w1_q4;
  wire [32:0] w1_q5;
  case_10209369_u1 u1(.clk(clk), .a1(bus1[4:4]), .a3(bus1[62:60] ^ {d, e}), .a5(bus1[61:57]), .a8(bus1[7:0]), .a33(bus1[45:13]), .s1(bus1[20:20]), .s3(bus1[34:32]), .s5(bus1[16:12]), .s8(bus1[56:49]), .s33(bus1[62:30]), .q0(w1_q0), .q1(w1_q1), .q2(w1_q2), .q3(w1_q3), .q4(w1_q4), .q5(w1_q5));
  wire [215:0] bus2 = {w1_q0, w1_q1, w1_q2, w1_q3, w1_q4, w1_q5, bus1};
  wire [32:0] w2_q0;
  wire [2:0] w2_q1;
  wire [39:0] w2_q2;
  wire [32:0] w2_q3;
  wire [10:0] w2_q4;
  wire [32:0] w2_q5;
  case_10209369_u1 u2(.clk(clk), .a1(bus2[1:1] ^ {d, e}), .a3(bus2[49:47]), .a5(bus2[81:77]), .a8(bus2[45:38] ^ {d, e}), .a33(bus2[174:142]), .s1(bus2[204:204]), .s3(bus2[75:73]), .s5(bus2[186:182]), .s8(bus2[84:77]), .s33(bus2[170:138]), .q0(w2_q0), .q1(w2_q1), .q2(w2_q2), .q3(w2_q3), .q4(w2_q4), .q5(w2_q5));
  assign o = {w2_q0, w2_q1, w2_q2, w2_q3, w2_q4, w2_q5, bus2};
endmodule
