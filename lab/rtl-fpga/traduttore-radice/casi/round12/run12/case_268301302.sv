
module case_268301302_u0(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [7:0] p);
  reg div1 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) div1 <= 0; else div1 <= ~div1;
  reg [1:0] r2_s; always @(posedge clk2 or negedge rst_n) if (!rst_n) r2_s <= 0; else r2_s <= {r2_s[0], 1'b1}; wire r2 = r2_s[1];
  wire h3, h4;
  assign h4 = (e[3] ^ en) | h3;
  assign h3 = (~sel) & h4;
  reg a5 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a5 = 0; else if (d[1]) a5 = ~a5;
  reg [5:0] t6; always @(posedge clk) t6 = (h3 ? d : d);
  reg [5:0] q7;
  always @(posedge clk or negedge r2) if (!r2) q7 <= 6'd5; else if (sel) q7 <= (a5 ? e : d);
  integer i8; reg [5:0] q9, q10; always @(posedge clk) for (i8 = 0; i8 < 6; i8 = i8 + 1) q9[i8] <= e[5 - i8]; always @(posedge clk) for (i8 = 0; i8 < 3; i8 = i8 + 1) q10[2 * i8] <= q9[i8];
  wire b11 = div1;
  reg f12; always @(posedge a5 or negedge r2) if (!r2) f12 <= 0; else f12 <= en;
  reg [5:0] q13;
  always @(posedge clk) if (!rst_n) q13 <= 6'h2a; else if (q7[0]) q13 <= (q7 + q7);
  assign o = {t6, q7, q9, q10, q13}; assign p = {en, sel, div1, h3, h4, a5, b11, f12};
endmodule

module case_268301302_u1_c0 #(parameter signed P0 = 3) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic integer f(input integer a, input integer b); integer s, i; begin s = a; unique if ((a & 1) == 1) s = 1; else if ((b & 1) == 1) s = 2; else s = 4; f = s; end endfunction
  localparam shortreal L0 = 33'sh470598be;
  localparam signed [2:0] L1 = (($rtoi(L0) && $rtoi(L0)) >= (1'h1 & P0));
  localparam W = (L1 & 7) + 1;
  wire [15:0] g;
  generate case (L1) 1'sb1: assign g = d + 2; 5: assign g = d ^ 5; default: assign g = d - 3; endcase endgenerate
  reg [W-1:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= {L1, a}; z <= f(d, L1); end
  assign y = {d > P0} + g;
  assign v = {q, z};
endmodule
module case_268301302_u1(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y0_1, output [40:0] v0_1, output reg [8:0] r0, output reg [8:0] r1, output reg [4:0] r2, output reg [4:0] r3);
  case_268301302_u1_c0 u0_0(clk, a, e, y0_0, v0_0);
  case_268301302_u1_c0 #(.P0(6)) u0_1(clk, a, d, y0_1, v0_1);
  always @(posedge clk) begin
    r0 <= (d == 8'd0 ? 8'd0 : d) / d;
    r1 <= d / (1'b1 ? e : 8'd3);
    r2 <= (~(~d) / e) + e;
    r3 <= d[7:0] / {e[7:4], e[3:0]};
  end
endmodule

module case_268301302(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [483:0] o);
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk | ~open2;
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [29:0] w0_o;
  wire [7:0] w0_p;
  case_268301302_u0 u0(.clk(clk), .clk2(gate2), .rst_n(late[1]), .en(bus0[17:17]), .sel(bus0[9:9] ^ {d, e}), .d(bus0[17:12]), .e(bus0[14:9]), .o(w0_o), .p(w0_p));
  wire [61:0] bus1 = {w0_o, w0_p, bus0};
  wire [40:0] w1_y0_0;
  wire [40:0] w1_v0_0;
  wire [40:0] w1_y0_1;
  wire [40:0] w1_v0_1;
  wire [8:0] w1_r0;
  wire [8:0] w1_r1;
  wire [4:0] w1_r2;
  wire [4:0] w1_r3;
  case_268301302_u1 u1(.clk(gate2), .a(bus1[11:11] ^ {d, e}), .d(bus1[39:32]), .e(bus1[9:2]), .y0_0(w1_y0_0), .v0_0(w1_v0_0), .y0_1(w1_y0_1), .v0_1(w1_v0_1), .r0(w1_r0), .r1(w1_r1), .r2(w1_r2), .r3(w1_r3));
  wire [253:0] bus2 = {w1_y0_0, w1_v0_0, w1_y0_1, w1_v0_1, w1_r0, w1_r1, w1_r2, w1_r3, bus1};
  wire [40:0] w2_y0_0;
  wire [40:0] w2_v0_0;
  wire [40:0] w2_y0_1;
  wire [40:0] w2_v0_1;
  wire [8:0] w2_r0;
  wire [8:0] w2_r1;
  wire [4:0] w2_r2;
  wire [4:0] w2_r3;
  case_268301302_u1 u2(.clk(gate2), .a(bus2[150:150]), .d(bus2[175:168]), .e(bus2[95:88] ^ {d, e}), .y0_0(w2_y0_0), .v0_0(w2_v0_0), .y0_1(w2_y0_1), .v0_1(w2_v0_1), .r0(w2_r0), .r1(w2_r1), .r2(w2_r2), .r3(w2_r3));
  wire some2 = w2_y0_0[0];
  wire [445:0] bus3 = {w2_y0_0, w2_v0_0, w2_y0_1, w2_v0_1, w2_r0, w2_r1, w2_r2, w2_r3, bus2};
  wire [29:0] w3_o;
  wire [7:0] w3_p;
  case_268301302_u0 u3(.clk(clk), .clk2(clk), .rst_n(rst_n), .en(bus3[354:354]), .sel(bus3[213:213] ^ {d, e}), .d(bus3[355:350]), .e(bus3[160:155]), .o(w3_o), .p(w3_p));
  wire some3 = w3_o[0];
  assign o = {w3_o, w3_p, bus3};
endmodule
