module case_268301594_u0_c0 #(parameter bit [1:0] P0 = 8) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function integer f(input integer a, input integer b); integer s, i; begin s = 0; unique if ((a & 1) == 1) s = 1; else if ((b & 1) == 1) s = 2; else s = 4; f = s; end endfunction
  localparam logic signed [5:0] L0 = (16'h1bcb ^ (P0 ? 0 : P0));
  localparam L1 = L0;
  localparam int L2 = P0;
  localparam W = (L0 & 7) + 1;
  reg [15:0] g;
  genvar i; generate for (i = 0; i < 16; i = i + 1) begin : b if (i < (L0 & 15)) always @(posedge clk) g[i] <= d[i % 8]; else always @(posedge clk) g[i] <= d[0] ^ a; end endgenerate
  reg [((L2 != 5)) & 7:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= f(d, L0); z <= d > P0; end
  assign y = {$signed(d) < P0} + g;
  assign v = q + (z << 4);
endmodule
module case_268301594_u0_c1 #(parameter P0 = 8, parameter shortreal P1 = 3.49) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic integer f(input integer a, input integer b); integer s, i; begin s = a; if (a > b) s = a - b; else if (a == 3) s = 9; f = s; end endfunction
  localparam logic signed [9:0] L0 = (8 | $rtoi(P1));
  localparam integer L1 = P0;
  localparam W = (L0 & 7) + 1;
  wire [15:0] g;
  generate case ((4 * L1)) 5'h14: assign g = d + 2; 33'sh1c5c1185d: assign g = d ^ 5; default: assign g = d - 3; endcase endgenerate
  reg [((P0 / L0)) & 7:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= $signed(d) < P0; z <= f(d, L0); end
  assign y = {d + L0} + g;
  assign v = q + (z << 4);
endmodule
module case_268301594_u0(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y0_1, output [40:0] v0_1, output [40:0] y0_2, output [40:0] v0_2, output [40:0] y1_0, output [40:0] v1_0, output [40:0] y1_1, output [40:0] v1_1, output reg [7:0] r0, output reg [4:0] r1, output reg [7:0] r2, output reg [12:0] r3); // verilator no_inline_module

  case_268301594_u0_c0 #(.P0(1'sb1)) u0_0(clk, a, e, y0_0, v0_0);
  case_268301594_u0_c0 #(.P0('1)) u0_1(clk, a, e, y0_1, v0_1);
  case_268301594_u0_c0 #(4'sh5) u0_2(clk, a, d ^ e, y0_2, v0_2);
  case_268301594_u0_c1 #(1'b1, -3.5) u1_0(clk, a, d ^ e, y1_0, v1_0);
  case_268301594_u0_c1 u1_1(clk, a, d, y1_1, v1_1); defparam u1_1.P0 = 3;
  always @(posedge clk) begin
    r0 <= {a, (d | 8'h0) / (e * 8'd1)};
    r1 <= $signed((d | 8'h0)) / $signed((d | 8'h0));
    r2 <= (1'b1 ? d : 8'd3) / ~(~e);
    r3 <= {a, (e * 8'd1) / (8'hff & e)};
  end
endmodule

module case_268301594_u1(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input [7:0] ka, input [0:7] kb, input [63:0] d, output reg [0:0] q0, output reg [0:0] q1);
  reg [0:31] v0;
  reg [8:0] v1;
  always @(posedge clk) begin
    v0 <= d[1 +: 32] ;
    q0 <= v0[i7u + i3s];
    v1 <= d[1 +: 9] ;
    q1 <= v1[5 - i5s];
  end
endmodule

module case_268301594(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [471:0] o);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg open; always @* if (!clk) open = en; wire gate = clk & open;
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk | ~open2;
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [40:0] w0_y0_0;
  wire [40:0] w0_v0_0;
  wire [40:0] w0_y0_1;
  wire [40:0] w0_v0_1;
  wire [40:0] w0_y0_2;
  wire [40:0] w0_v0_2;
  wire [40:0] w0_y1_0;
  wire [40:0] w0_v1_0;
  wire [40:0] w0_y1_1;
  wire [40:0] w0_v1_1;
  wire [7:0] w0_r0;
  wire [4:0] w0_r1;
  wire [7:0] w0_r2;
  wire [12:0] w0_r3;
  case_268301594_u0 u0(.clk(~clk), .a(bus0[12:12] ^ {d, e}), .d(bus0[17:10] ^ {d, e}), .e(bus0[11:4] ^ {d, e}), .y0_0(w0_y0_0), .v0_0(w0_v0_0), .y0_1(w0_y0_1), .v0_1(w0_v0_1), .y0_2(w0_y0_2), .v0_2(w0_v0_2), .y1_0(w0_y1_0), .v1_0(w0_v1_0), .y1_1(w0_y1_1), .v1_1(w0_v1_1), .r0(w0_r0), .r1(w0_r1), .r2(w0_r2), .r3(w0_r3));
  wire [467:0] bus1 = {w0_y0_0, w0_v0_0, w0_y0_1, w0_v0_1, w0_y0_2, w0_v0_2, w0_y1_0, w0_v1_0, w0_y1_1, w0_v1_1, w0_r0, w0_r1, w0_r2, w0_r3, bus0};
  wire [0:0] w1_q0;
  wire [0:0] w1_q1;
  case_268301594_u1 u1(.clk(clk), .i1u(bus1[228:228]), .i1s(bus1[97:97]), .i2u(bus1[146:145]), .i2s(bus1[399:398] ^ {d, e}), .i3u(bus1[402:400]), .i3s(bus1[238:236]), .i4u(bus1[146:143] ^ {d, e}), .i4s(bus1[166:163]), .i5u(bus1[336:332]), .i5s(bus1[208:204]), .i6u(bus1[152:147]), .i6s(bus1[450:445]), .i7u(bus1[330:324]), .i7s(bus1[171:165] ^ {d, e}), .ka(bus1[176:169] ^ {d, e}), .kb(bus1[209:202]), .d(bus1[178:115]), .q0(w1_q0), .q1(w1_q1));
  wire [469:0] bus2 = {w1_q0, w1_q1, bus1};
  wire [0:0] w2_q0;
  wire [0:0] w2_q1;
  case_268301594_u1 u2(.clk(clk), .i1u(bus2[454:454] ^ {d, e}), .i1s(bus2[106:106]), .i2u(bus2[181:180]), .i2s(bus2[107:106] ^ {d, e}), .i3u(bus2[13:11]), .i3s(bus2[302:300] ^ {d, e}), .i4u(bus2[349:346]), .i4s(bus2[275:272]), .i5u(bus2[282:278]), .i5s(bus2[35:31] ^ {d, e}), .i6u(bus2[399:394]), .i6s(bus2[231:226] ^ {d, e}), .i7u(bus2[302:296]), .i7s(bus2[267:261]), .ka(bus2[207:200]), .kb(bus2[463:456] ^ {d, e}), .d(bus2[196:133]), .q0(w2_q0), .q1(w2_q1));
  assign o = {w2_q0, w2_q1, bus2};
endmodule
