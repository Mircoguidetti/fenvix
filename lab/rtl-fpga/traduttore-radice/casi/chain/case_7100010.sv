module case_7100010_u0(input clk, input [0:0] a1, input [2:0] a3, input [4:0] a5, input [7:0] a8, input [32:0] a33, input signed [0:0] s1, input signed [2:0] s3, input signed [4:0] s5, input signed [7:0] s8, input signed [32:0] s33, output reg [3:0] q0, output reg [7:0] q1, output reg signed [64:0] q2, output reg signed [3:0] q3, output reg signed [15:0] q4, output reg signed [7:0] q5); // verilator no_inline_module

  localparam [30:0] P0 = (((8'h19 ~^ 5'sd0) || (6'h16 % 2'sh0)) ? byte'(4'sb1100) : 5'd0);
  localparam signed [15:0] P1 = ($signed((2'sd0 / P0)) * (P0 === (5'h19 | 8'hac)));
  localparam P2 = (P0 << 2'd0);
  always @(posedge clk) begin
    q0 <= s5 && ((40'(~^(4'hb)) !== 32'shd642667e) === (6'd0 >= (P2 >> 5'hc)));
    q1 <= {6'(6'sd0), 3'(P0)};
    q2 <= (5'sh13 ^ (P1 >> 114)) ^ a3;
    q3 <= ({3'(8'bx011x1x1), 3'((14 & 3'h1))} + 2'sh0) <= s5;
    case (a1) ((~^(16'sd0) !== 6'h3a) >> 6'sh2d): q4 <= s8; '1: q4 <= (((P0 < 4'sh2) - P1) !== ($signed(3'sh5) | 4'h3)); default: q4 <= 16'b1xxx0x11x0101xz1; endcase
    if (a8 == (|(5'sh10) != ((&(P2) >= byte'(3'sh0)) === 6'sh8))) q5 <= a8; else q5 <= (^((4'sh9 | 8'hf)) || ~(+({7'(P2), 3'(53)})));
  end
endmodule


module case_7100010_u1(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [2:0] p);
  reg [5:0] ram1 [0:3]; wire [2:0] ram1_a = (sel ? e : d); wire [2:0] ram1_b = (d - 6'd63); wire [5:0] ram1_d = e; wire [5:0] ram1_e = d; reg [5:0] rd2;
  always @(posedge clk) if (e[0]) ram1[ram1_a][1:0] <= ram1_d[1:0];
  always @(posedge clk) if (((~en) | (~en))) ram1[ram1_a][3:2] <= ram1_d[3:2];
  always @(posedge clk) if (e[2]) ram1[ram1_a][5:4] <= ram1_d[5:4];
  always @(posedge clk) if (en) ram1[ram1_b][1:0] <= ram1_e[1:0];
  always @(posedge clk) if (e[5]) ram1[ram1_b][3:2] <= ram1_e[3:2];
  always @(posedge clk) if (sel) ram1[ram1_b][5:4] <= ram1_e[5:4];
  always @(posedge clk) rd2 <= ram1[ram1_b];
  integer i3; reg [5:0] q4, q5; always @(posedge clk) for (i3 = 0; i3 < 6; i3 = i3 + 1) q4[i3] <= rd2[5 - i3]; always @(posedge clk) for (i3 = 0; i3 < 3; i3 = i3 + 1) q5[2 * i3] <= q4[i3];
  reg [5:0] t6; always @(posedge clk) t6 = (rd2 | 6'd63);
  reg div7 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) div7 <= 0; else div7 <= ~div7;
  reg [5:0] q8;
  always @(negedge div7) q8 <= (t6 | 6'd0);
  reg [5:0] q9;
  always @(posedge clk or negedge rst_n) if (!rst_n) q9 <= 6'd63; else if ((t6[2] & en)) q9 <= (d ^ t6); else q9 <= (q9 | q5);
  reg [5:0] q10;
  always @(posedge clk or negedge rst_n) if (!rst_n) q10 <= 6'd63; else q10 <= q8;
  assign o = {rd2, q4, q5, t6, q8, q9, q10}; assign p = {en, sel, div7};
endmodule

module case_7100010(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [173:0] o);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg open; always @* if (!clk) open = en; wire gate = clk & open;
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk | ~open2;
  wire [23:0] bus0 = {d, e};
  wire [3:0] w0_q0;
  wire [7:0] w0_q1;
  wire [64:0] w0_q2;
  wire [3:0] w0_q3;
  wire [15:0] w0_q4;
  wire [7:0] w0_q5;
  case_7100010_u0 u0(.clk(half), .a1(bus0[10:10]), .a3(bus0[16:14]), .a5(bus0[20:16]), .a8(bus0[11:4]), .a33(bus0[23:0]), .s1(bus0[21:21]), .s3(bus0[16:14]), .s5(bus0[12:8] ^ {d, e}), .s8(bus0[8:1]), .s33(bus0[23:0]), .q0(w0_q0), .q1(w0_q1), .q2(w0_q2), .q3(w0_q3), .q4(w0_q4), .q5(w0_q5));
  wire some0 = w0_q0[0];
  wire [128:0] bus1 = {w0_q0, w0_q1, w0_q2, w0_q3, w0_q4, w0_q5, bus0};
  wire [41:0] w1_o;
  wire [2:0] w1_p;
  case_7100010_u1 u1(.clk(some0), .clk2(clk2), .rst_n(bus1[40]), .en(bus1[76:76]), .sel(bus1[44:44] ^ {d, e}), .d(bus1[72:67]), .e(bus1[11:6]), .o(w1_o), .p(w1_p));
  assign o = {w1_o, w1_p, bus1};
endmodule
