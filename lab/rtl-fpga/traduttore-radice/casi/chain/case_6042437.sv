module case_6042437_u0(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input [8:0] i9u, input signed [8:0] i9s, input [11:0] i12u, input signed [11:0] i12s, input [15:0] i16u, input signed [15:0] i16s, input [30:0] i31u, input signed [30:0] i31s, input [31:0] i32u, input signed [31:0] i32s, input [32:0] i33u, input signed [32:0] i33s, output reg [31:0] q0, output reg [23:0] q1, output reg signed [23:0] q2, output reg [64:0] q3, output reg [47:0] q4, output reg [0:0] q5);
  typedef struct packed {logic signed [2:0] a; logic [4:0] b;} st;
  localparam signed [3:0] PS = -3; localparam [4:0] PU = 21; localparam PI = -7;
  st s; assign s = i9u; reg signed [5:0] m [0:3];
  function automatic signed [6:0] fs(input signed [4:0] x, input [3:0] y); fs = x - y; endfunction
  function automatic [8:0] fu(input [6:0] x, input signed [7:0] y); fu = x + y; endfunction
  function automatic signed [15:0] fm(input signed [2:0] x, input signed [9:0] y); fm = x * y; endfunction
  logic signed [3:0] c0; always_comb begin c0 = (i31s ? (i31s >= i31u) : ((i1s == i5u) + i3u[2:2])); if (i31u) c0 = {3{i4s}}; end
  logic [33:0] c5; always_comb begin c5 = (i9s - i32s); if ((i2u[1:0] && i1s)) c5 = i3s; end
  always @(posedge clk) begin
    m[i2u] <= i6s;
    q0 <= c0;
    q1 <= (^(byte'(i33s)) == (i2u | (i3s <= (i33u ~^ 3'sh5))));
    q2 <= (i16s[14:4] ? unsigned'(i31u) : (((i3u ? i12s : m[0]) * i6u[3:0]) * (i31s | ((i16s) & (i1s)))));
    q3 <= (i2u) | (i31s[25]);
    q4 <= (i16s >= (i7s == i9s[5:5]));
    q5 <= c5;
  end
endmodule


module case_6042437_u1(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [5:0] o, output [5:0] p);
  reg a1 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a1 = 0; else if (en) a1 = ~a1;
  wire b2 = (d[3] & ((~a1) ^ (~en)));
  reg hold4; always @(negedge a1) hold4 <= a1; wire gclk3 = a1 & hold4;
  reg f5; always @(posedge a1) f5 <= a1;
  reg [2:0] a6_n = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a6_n = 0; else a6_n = a6_n + 1; wire a6 = a6_n[0];
  reg [5:0] q7 = 6'h2a;
  always @(negedge clk or negedge rst_n) if (!rst_n) q7 <= 6'd0; else q7 <= (e ^ 6'd5);
  assign o = {q7}; assign p = {en, sel, a1, b2, f5, a6};
endmodule

module case_6042437(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [229:0] o);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [31:0] w0_q0;
  wire [23:0] w0_q1;
  wire [23:0] w0_q2;
  wire [64:0] w0_q3;
  wire [47:0] w0_q4;
  wire [0:0] w0_q5;
  case_6042437_u0 u0(.clk(clk), .i1u(bus0[9:9]), .i1s(bus0[7:7] ^ {d, e}), .i2u(bus0[1:0]), .i2s(bus0[10:9]), .i3u(bus0[23:21]), .i3s(bus0[15:13]), .i4u(bus0[4:1]), .i4s(bus0[14:11] ^ {d, e}), .i5u(bus0[10:6]), .i5s(bus0[6:2]), .i6u(bus0[19:14]), .i6s(bus0[20:15]), .i7u(bus0[18:12] ^ {d, e}), .i7s(bus0[9:3] ^ {d, e}), .i9u(bus0[21:13] ^ {d, e}), .i9s(bus0[19:11]), .i12u(bus0[20:9]), .i12s(bus0[20:9] ^ {d, e}), .i16u(bus0[15:0]), .i16s(bus0[17:2] ^ {d, e}), .i31u(bus0[23:0]), .i31s(bus0[23:0]), .i32u(bus0[23:0]), .i32s(bus0[23:0]), .i33u(bus0[23:0]), .i33s(bus0[23:0]), .q0(w0_q0), .q1(w0_q1), .q2(w0_q2), .q3(w0_q3), .q4(w0_q4), .q5(w0_q5));
  wire [217:0] bus1 = {w0_q0, w0_q1, w0_q2, w0_q3, w0_q4, w0_q5, bus0};
  wire [5:0] w1_o;
  wire [5:0] w1_p;
  case_6042437_u1 u1(.clk(clk2), .clk2(clk), .rst_n(bus1[90]), .en(bus1[130:130]), .sel(bus1[98:98]), .d(bus1[21:16]), .e(bus1[156:151]), .o(w1_o), .p(w1_p));
  wire some1 = w1_o[0];
  assign o = {w1_o, w1_p, bus1};
endmodule
