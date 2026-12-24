module case_45500880_u0(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [4:0] p);
  wire gclk1 = clk & sel;
  reg [5:0] q3 = 6'd0;
  always @(posedge clk or negedge rst_n) if (!rst_n) q3 <= 6'd0; else if (e[0]) q3 <= (q3 ^ e); else q3 <= (d - 6'd0);
  reg [5:0] mem4 [0:7]; wire [3:0] mem4_a = (q3 & 6'h2a); wire [3:0] mem4_b = (d + 6'd0);
  always @(posedge clk) if (sel) mem4[mem4_a] <= (d - 6'd5);
  wire [5:0] rd5 = mem4[mem4_b];
  wire r6 = rst_n | en;
  reg hold8; always @* if (!clk) hold8 = sel; wire gclk7 = clk & hold8;
  reg [5:0] s9; always @(d) s9 = d + e;
  reg f10; always @(posedge gclk7 or negedge rst_n) if (!rst_n) f10 <= 0; else f10 <= en;
  reg [5:0] q11;
  always @(posedge gclk1 or negedge rst_n) if (!rst_n) q11 <= 6'd63; else if (!rst_n) q11 <= 6'd0; else if ((en ^ f10)) q11 <= s9;
  reg [5:0] q12 = 6'd63;
  always @(posedge clk) if (!rst_n) q12 <= 6'd0; else q12 <= q12;
  reg f13 = 1; always @(posedge gclk7) f13 <= sel;
  wire [5:0] w14 = q12;
  reg div15; always @(posedge gclk7 or negedge rst_n) if (!rst_n) div15 <= 0; else div15 <= ~div15;
  reg [5:0] q16;
  always @(negedge gclk7 or negedge r6) if (!r6) q16 <= 6'd63; else if (f10) q16 <= (en ? s9 : q3);
  assign o = {q3, rd5, s9, q11, q12, w14, q16}; assign p = {en, sel, f10, f13, div15};
endmodule

module case_45500880_u1(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input [8:0] i9u, input signed [8:0] i9s, input [11:0] i12u, input signed [11:0] i12s, input [15:0] i16u, input signed [15:0] i16s, input [30:0] i31u, input signed [30:0] i31s, input [31:0] i32u, input signed [31:0] i32s, input [32:0] i33u, input signed [32:0] i33s, output reg signed [64:0] q0, output reg [12:0] q1, output reg signed [1:0] q2, output reg [0:0] q3, output reg signed [6:0] q4, output reg signed [47:0] q5);
  typedef struct packed {logic signed [2:0] a; logic [4:0] b;} st;
  localparam signed [3:0] PS = -3; localparam [4:0] PU = 21; localparam PI = -7;
  st s; assign s = i9u; reg signed [5:0] m [0:3];
  function automatic signed [6:0] fs(input signed [4:0] x, input [3:0] y); fs = x - y; endfunction
  function automatic [8:0] fu(input [6:0] x, input signed [7:0] y); fu = x + y; endfunction
  function automatic signed [15:0] fm(input signed [2:0] x, input signed [9:0] y); fm = x * y; endfunction
  wire [10:0] w1 = !(i32s);
  logic signed [3:0] c2; always_comb begin c2 = (26 ^ i3u); if (((-6 << 4) << 8)) c2 = i1s; end
  always @(posedge clk) begin
    m[i2u] <= i6s;
    q0 <= (i12u & m[0]);
    q1 <= w1;
    q2 <= c2;
    case ($signed($signed((m[3] | i5u)))) byte'(i9u): q3 <= ((m[2] << 7) < ((m[2] > i2u) ~^ ((i3u) & (-8)))); signed'(+(i2u)), PU: q3 <= i12u[3]; default: q3 <= &(i6s); endcase
    q4 <= ((i3s <= ((32'd923072741 ^ -9) | i6u)) > PS);
    q5 <= (unsigned'(i3s) % (i9s ? i2u : -(i2u)));
  end
endmodule

module case_45500880(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [206:0] o);
  reg open; always @* if (!clk) open = en; wire gate = clk & open;
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk & open2;
  wire [23:0] bus0 = {d, e};
  wire [41:0] w0_o;
  wire [4:0] w0_p;
  case_45500880_u0 u0(.clk(gate), .clk2(gate), .rst_n(rst_n), .en(bus0[0:0]), .sel(bus0[4:4]), .d(bus0[8:3]), .e(bus0[13:8] ^ {d, e}), .o(w0_o), .p(w0_p));
  wire [70:0] bus1 = {w0_o, w0_p, bus0};
  wire [64:0] w1_q0;
  wire [12:0] w1_q1;
  wire [1:0] w1_q2;
  wire [0:0] w1_q3;
  wire [6:0] w1_q4;
  wire [47:0] w1_q5;
  case_45500880_u1 u1(.clk(clk2), .i1u(bus1[25:25]), .i1s(bus1[47:47]), .i2u(bus1[48:47] ^ {d, e}), .i2s(bus1[41:40] ^ {d, e}), .i3u(bus1[45:43]), .i3s(bus1[69:67]), .i4u(bus1[6:3]), .i4s(bus1[42:39]), .i5u(bus1[67:63] ^ {d, e}), .i5s(bus1[25:21]), .i6u(bus1[8:3] ^ {d, e}), .i6s(bus1[39:34]), .i7u(bus1[20:14] ^ {d, e}), .i7s(bus1[43:37] ^ {d, e}), .i9u(bus1[52:44] ^ {d, e}), .i9s(bus1[9:1]), .i12u(bus1[35:24]), .i12s(bus1[27:16] ^ {d, e}), .i16u(bus1[22:7]), .i16s(bus1[59:44]), .i31u(bus1[37:7]), .i31s(bus1[56:26]), .i32u(bus1[44:13]), .i32s(bus1[59:28]), .i33u(bus1[58:26]), .i33s(bus1[53:21]), .q0(w1_q0), .q1(w1_q1), .q2(w1_q2), .q3(w1_q3), .q4(w1_q4), .q5(w1_q5));
  wire some1 = w1_q0[0];
  assign o = {w1_q0, w1_q1, w1_q2, w1_q3, w1_q4, w1_q5, bus1};
endmodule
