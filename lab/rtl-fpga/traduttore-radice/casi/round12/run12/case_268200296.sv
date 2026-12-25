module case_268200296_u0_c0 #(parameter int P0 = 2, parameter signed P1 = 3'h0, parameter int P2 = 1'sh1) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function integer f(input integer a, input integer b); integer s, i; begin s = 0; i = a; while (i > 1) begin i = i >> 1; s = s + 1; end f = s; end endfunction
  localparam int L0 = (^(P2) ? (P0 > P1) : int'(P1));
  localparam L1 = $clog2((P0 == P1));
  localparam real L2 = ((P0 ? L1 : P1) < (P0 ? L1 : P0));
  localparam W = (L1 & 7) + 1;
  reg [15:0] g;
  genvar i; generate for (i = 0; i < 16; i = i + 1) begin : b if (i < (L1 & 15)) always @(posedge clk) g[i] <= d[i % 8]; else always @(posedge clk) g[i] <= d[0] ^ a; end endgenerate
  reg [((P2 ? P0 : P1)) ? 5 : 2:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= (4 & 8'shd1); z <= d + L1; end
  assign y = {L1 ? d : 3} + g;
  assign v = {q, z};
endmodule
module case_268200296_u0_c1 #(parameter [15:0] P0 = 1'sb1, parameter shortreal P1 = 2.5) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic int f(input int a, input int b); int s, i; begin  i = a; while (i > 1) begin i = i >> 1; s = s + 1; end f = s; end endfunction
  localparam real L0 = ((1 != (P1 > 1.5)) ? ((P1 > 1.5) ? (P1 > 1.5) : P0) : ((P1 > 1.5) > P0));
  localparam shortint L1 = ((int'(L0) == int'(L0)) ? (P0 ? P0 : int'(L0)) : ((P1 > 1.5) < P0));
  localparam L2 = L1;
  localparam W = (int'(L0) & 7) + 1;
  wire [15:0] g;
  generate if (int'(L0)) assign g = d + 1; else assign g = ~d; endgenerate
  reg [W-1:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= {int'(L0), a}; z <= P0; end
  assign y = {d + int'(L0)} + g;
  assign v = q + (z << 4);
endmodule
module case_268200296_u0(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y0_1, output [40:0] v0_1, output [40:0] y0_2, output [40:0] v0_2, output [40:0] y1_0, output [40:0] v1_0, output reg [4:0] r0, output reg [7:0] r1, output reg [4:0] r2, output reg [12:0] r3); // verilator no_inline_module

  case_268200296_u0_c0 #(1'sb1) u0_0(clk, a, d ^ e, y0_0, v0_0);
  case_268200296_u0_c0 #(16'sh74df, 4'shd, 3'h7) u0_1(clk, a, d ^ e, y0_1, v0_1);
  case_268200296_u0_c0 #(.P1(16'h64da)) u0_2(clk, a, e, y0_2, v0_2);
  case_268200296_u0_c1 u1_0(clk, a, e, y1_0, v1_0); defparam u1_0.P0 = 3'h2; defparam u1_0.P1 = 3.49;
  always @(posedge clk) begin
    r0 <= (d * 8'd1) / (8'hff & d);
    r1 <= {a, d / ~(~e)};
    r2 <= $signed(e[7:0]) / $signed({e[7:4], e[3:0]});
    r3 <= (d * 8'd1) / (e * 8'd1);
  end
endmodule

module case_268200296_u1(input clk, input rst, input rst_n, input [0:0] a, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [31:0] g, output reg signed [2:0] q0, output reg [0:0] q1, output reg [19:0] q2, output reg signed [19:0] q3);
  wire [3:0] h0; wire signed [19:0] l0; assign {h0, l0} = g;
  always @(posedge clk) q0 <= h0 ^ l0;
  typedef enum logic [2:0] {S1A = 4, S1B = 6, S1C = 7, S1D = 5} t1; t1 s1, n1;
  always_comb begin n1 = s1; case (s1) S1D: if ((($signed(c) == e) << 3)) n1 = S1B; S1A: if (((g ? a : a) ? (b == c[0:0]) : (e ? f : {g, b}))) n1 = S1B; else n1 = S1C; S1B: if (((g * g) >> 4)) n1 = S1B; default: n1 = S1C; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) s1 <= S1B; else s1 <= n1;
  always_ff @(posedge clk) q1 <= s1 == S1C ? ((d[7:7] - g[20:11]) >= (e >> 0)) : s1;
  always @(posedge clk) casex (b) 4'b00?0: q2 <= e; 4'bx11x: q2 <= a; 4'd4: q2 <= ((c + {c, b}) == g); 4'b?001: q2 <= ((c | g[26:22]) ? (d ? d : 5'sd7) : g[28:22]); 4'b?00?: q2 <= (c != ($signed(e) | g[30:6])); default: q2 <= (f[12:10] - (e ^ g)); endcase
  genvar i3; wire [3:0] v3; generate for (i3 = 0; i3 < 2; i3 = i3 + 1) begin : g3
    reg [1:0] r; always @(posedge clk) if (d[i3]) r <= r + i3;
    end endgenerate
  always @(posedge clk) q3 <= {g3[1].r, g3[0].r};
endmodule

module case_268200296(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [426:0] o);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg open; always @* if (!clk) open = en; wire gate = clk & open;
  wire [23:0] bus0 = {d, e};
  wire [40:0] w0_y0_0;
  wire [40:0] w0_v0_0;
  wire [40:0] w0_y0_1;
  wire [40:0] w0_v0_1;
  wire [40:0] w0_y0_2;
  wire [40:0] w0_v0_2;
  wire [40:0] w0_y1_0;
  wire [40:0] w0_v1_0;
  wire [4:0] w0_r0;
  wire [7:0] w0_r1;
  wire [4:0] w0_r2;
  wire [12:0] w0_r3;
  case_268200296_u0 u0(.clk(half), .a(bus0[9:9]), .d(bus0[10:3] ^ {d, e}), .e(bus0[15:8] ^ {d, e}), .y0_0(w0_y0_0), .v0_0(w0_v0_0), .y0_1(w0_y0_1), .v0_1(w0_v0_1), .y0_2(w0_y0_2), .v0_2(w0_v0_2), .y1_0(w0_y1_0), .v1_0(w0_v1_0), .r0(w0_r0), .r1(w0_r1), .r2(w0_r2), .r3(w0_r3));
  wire some0 = w0_y0_0[0];
  wire [382:0] bus1 = {w0_y0_0, w0_v0_0, w0_y0_1, w0_v0_1, w0_y0_2, w0_v0_2, w0_y1_0, w0_v1_0, w0_r0, w0_r1, w0_r2, w0_r3, bus0};
  wire [2:0] w1_q0;
  wire [0:0] w1_q1;
  wire [19:0] w1_q2;
  wire [19:0] w1_q3;
  case_268200296_u1 u1(.clk(gate), .rst(~rst_n), .rst_n(rst_n), .a(bus1[182:182]), .b(bus1[272:269]), .c(bus1[30:27] ^ {d, e}), .d(bus1[102:95]), .e(bus1[49:42]), .f(bus1[136:124]), .g(bus1[262:231]), .q0(w1_q0), .q1(w1_q1), .q2(w1_q2), .q3(w1_q3));
  assign o = {w1_q0, w1_q1, w1_q2, w1_q3, bus1};
endmodule
