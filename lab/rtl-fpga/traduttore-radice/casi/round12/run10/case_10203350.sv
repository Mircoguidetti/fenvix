module case_10203350_u0(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input [7:0] ka, input [0:7] kb, input [63:0] d, output reg [30:0] q0, output reg [0:59] q1, output reg [8:2] q2, output reg [18:3] q3, output reg [31:30] q4);

  always @(posedge clk) begin
    q0[{i5u, 1'b0} +: 4] <= d[3:0];
    q1[(i1s >> 1) -: 8] <= d[7:0];
    q2[i5s] <= d[0:0];
    q3[(i5s >> 1)] <= d[0:0];
    q4[i5u - 3 +: 2] <= d[1:0];
  end
endmodule

module case_10203350_u1(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input [7:0] ka, input [0:7] kb, input [63:0] d, output reg [7:0] q0, output reg [7:0] q1); // verilator no_inline_module

  reg [7:0] m0 [11:4];
  reg [7:0] m1 [1:1];
  always @(posedge clk) begin
    m0[4 + (d[15:8] % 8)] <= d[7:0];
    q0 <= m0[(i2s >> 1)];
    m1[1 + (d[15:8] % 1)] <= d[7:0];
    q1 <= m1[i7s];
  end
endmodule

module case_10203350_u2(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input [7:0] ka, input [0:7] kb, input [63:0] d, output reg [2:0] q0, output reg [0:0] q1, output reg [2:0] q2, output reg [1:0] q3, output reg [7:0] q4); // verilator no_inline_module

  reg [24:16] v0;
  reg [2:2] v1;
  reg [16:75] v2;
  reg signed [59:0] v3;
  reg [19:3] v4;
  always @(posedge clk) begin
    v0 <= d[1 +: 9] ;
    q0 <= v0[5 - i6u +: 3];
    v1 <= d[0 +: 1] ;
    q1 <= v1[i5s - 3];
    v2 <= d[3 +: 60] ;
    q2 <= v2[~i7u -: 3];
    v3 <= d[1 +: 60] ;
    q3 <= v3[i4s -: 2];
    v4 <= d[0 +: 17] ;
    q4 <= v4[i5u + 1 +: 8];
  end
endmodule

module case_10203350_u3(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [3:0] p);
  reg [5:0] q1;
  always @(posedge clk) q1 <= (en ? d : d);
  reg [5:0] q2;
  always @(negedge clk or negedge rst_n) if (!rst_n) q2 <= 6'd5; else if (sel) q2 <= e;
  reg [5:0] q3 = 6'h2a;
  always @(posedge clk or negedge rst_n) if (!rst_n) q3 <= 6'd5; else if (en) q3 <= e; else q3 <= (((en | d[2]) & en) ? e : e);
  reg [5:0] q4 = 6'd5;
  always_ff @(negedge clk iff q2[2]) if ((sel | (en | en))) q4 <= (e | 6'd5); else q4 <= q1;
  reg f5 = 1; always @(posedge clk or negedge rst_n) if (!rst_n) f5 <= 1; else f5 <= sel;
  wire mclk6 = f5 ? clk : clk;
  reg f7; always @(negedge mclk6 or negedge rst_n) if (!rst_n) f7 <= 1; else f7 <= (~en);
  reg [5:0] q8;
  always @(posedge clk or negedge f5) if (!f5) q8 <= 6'd63; else if (!f5) q8 <= 6'd63; else q8 <= (q1 + q3);
  reg [5:0] q9;
  always @(posedge clk or negedge rst_n) if (!rst_n) q9 <= 6'd63; else if (d[4]) q9 <= (q9 & q1);
  assign o = {q1, q2, q3, q4, q8, q9}; assign p = {en, sel, f5, f7};
endmodule

module case_10203350(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [212:0] o);
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk | ~open2;
  wire [23:0] bus0 = {d, e};
  wire [30:0] w0_q0;
  wire [59:0] w0_q1;
  wire [6:0] w0_q2;
  wire [15:0] w0_q3;
  wire [1:0] w0_q4;
  case_10203350_u0 u0(.clk(clk2), .i1u(bus0[21:21]), .i1s(bus0[16:16] ^ {d, e}), .i2u(bus0[7:6]), .i2s(bus0[4:3] ^ {d, e}), .i3u(bus0[22:20]), .i3s(bus0[21:19]), .i4u(bus0[6:3]), .i4s(bus0[3:0]), .i5u(bus0[9:5]), .i5s(bus0[18:14]), .i6u(bus0[18:13] ^ {d, e}), .i6s(bus0[16:11] ^ {d, e}), .i7u(bus0[17:11]), .i7s(bus0[12:6]), .ka(bus0[7:0]), .kb(bus0[7:0] ^ {d, e}), .d(bus0[23:0]), .q0(w0_q0), .q1(w0_q1), .q2(w0_q2), .q3(w0_q3), .q4(w0_q4));
  wire [139:0] bus1 = {w0_q0, w0_q1, w0_q2, w0_q3, w0_q4, bus0};
  wire [7:0] w1_q0;
  wire [7:0] w1_q1;
  case_10203350_u1 u1(.clk(clk), .i1u(bus1[6:6] ^ {d, e}), .i1s(bus1[90:90] ^ {d, e}), .i2u(bus1[120:119]), .i2s(bus1[118:117] ^ {d, e}), .i3u(bus1[72:70]), .i3s(bus1[124:122]), .i4u(bus1[22:19]), .i4s(bus1[42:39] ^ {d, e}), .i5u(bus1[126:122]), .i5s(bus1[75:71]), .i6u(bus1[40:35] ^ {d, e}), .i6s(bus1[13:8]), .i7u(bus1[48:42]), .i7s(bus1[84:78] ^ {d, e}), .ka(bus1[102:95] ^ {d, e}), .kb(bus1[134:127]), .d(bus1[124:61]), .q0(w1_q0), .q1(w1_q1));
  wire [155:0] bus2 = {w1_q0, w1_q1, bus1};
  wire [2:0] w2_q0;
  wire [0:0] w2_q1;
  wire [2:0] w2_q2;
  wire [1:0] w2_q3;
  wire [7:0] w2_q4;
  case_10203350_u2 u2(.clk(clk), .i1u(bus2[67:67] ^ {d, e}), .i1s(bus2[76:76]), .i2u(bus2[72:71] ^ {d, e}), .i2s(bus2[1:0]), .i3u(bus2[35:33]), .i3s(bus2[112:110]), .i4u(bus2[16:13] ^ {d, e}), .i4s(bus2[142:139]), .i5u(bus2[115:111] ^ {d, e}), .i5s(bus2[49:45]), .i6u(bus2[143:138]), .i6s(bus2[138:133] ^ {d, e}), .i7u(bus2[29:23] ^ {d, e}), .i7s(bus2[127:121]), .ka(bus2[142:135]), .kb(bus2[114:107]), .d(bus2[94:31]), .q0(w2_q0), .q1(w2_q1), .q2(w2_q2), .q3(w2_q3), .q4(w2_q4));
  wire some2 = w2_q0[0];
  wire [172:0] bus3 = {w2_q0, w2_q1, w2_q2, w2_q3, w2_q4, bus2};
  wire [35:0] w3_o;
  wire [3:0] w3_p;
  case_10203350_u3 u3(.clk(clk), .clk2(clk), .rst_n(rst_n), .en(bus3[68:68] ^ {d, e}), .sel(bus3[102:102]), .d(bus3[93:88]), .e(bus3[72:67]), .o(w3_o), .p(w3_p));
  assign o = {w3_o, w3_p, bus3};
endmodule
