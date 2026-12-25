// piece parameters
module case_999530174_u0_c0 #(parameter signed [15:0] P0 = 1'sb1, parameter signed [7:0] P1 = 8'hf4) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic integer f(input integer a, input integer b); integer s, i; begin s = 3; i = a; while (i > 1) begin i = i >> 1; s = s + 1; end f = s; end endfunction
  localparam L0 = P0;
  localparam bit [5:0] L1 = ((P0 * L0) | (8'hd9 % P0));
  localparam W = (L1 & 7) + 1;
  wire [15:0] g;
  generate if (L1 > 1'h1) assign g = d + 1; else assign g = ~d; endgenerate
  reg [W-1:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= $signed(d) < L1; z <= d[L1 & 7]; end
  assign y = {d + L1} + g;
  assign v = {q, z};
endmodule
module case_999530174_u0(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y0_1, output [40:0] v0_1, output [40:0] y0_2, output [40:0] v0_2, output reg [7:0] r0, output reg [8:0] r1, output reg [7:0] r2, output reg [7:0] r3);
  case_999530174_u0_c0 #(.P1('0)) u0_0(clk, a, d, y0_0, v0_0);
  case_999530174_u0_c0 u0_1(clk, a, e, y0_1, v0_1); defparam u0_1.P0 = 1'b1; defparam u0_1.P1 = '1;
  case_999530174_u0_c0 u0_2(clk, a, d, y0_2, v0_2);
  always @(posedge clk) begin
    r0 <= d / (d == 8'd0 ? 8'd0 : d);
    r1 <= ((d ^ 8'd0) / (1'b1 ? e : 8'd3)) + e;
    r2 <= (e ^ 8'd0) / (e + 8'd0);
    r3 <= (e + 8'd0) / (e + 8'd0);
  end
endmodule

// piece c_gt3
module case_999530174_u1(input clk, input [7:0] a, input [7:0] b, input [7:0] c, output [47:0] y);
logic [7:0] T[8]; initial for (int i=0;i<8;i++) T[i] = 8'(i*37+5);
function automatic [7:0] f(input [7:0] x, input [7:0] y, input [2:0] n); logic [7:0] v, w; logic [7:0] m[4]; v = x; w = y; for (int q=0;q<4;q++) m[q] = x + 8'(q); if (n == 0) return x ^ (y >> 1); for (int i0=0; i0<3; i0++) begin for (int i1=0; i1<n; i1++) begin v = (T[x[2:0]] - T[3'(n)]); w[{n[0],2'b0} +: 4] = w; if (x[6]) continue; w = x[3 +: 1]; end  v[n] = m[n[1:0]]; if (x[5]) break; end v = g(w, (8'd209 - v[x[2:0]]), n - 3'd1); w = v[n +: 1]; return ((T[3'(n)] ^ w) & (x + v)); endfunction
function automatic [7:0] g(input [7:0] x, input [7:0] y, input [2:0] n); logic [7:0] v, w; logic [7:0] m[4]; v = x; w = y; for (int q=0;q<4;q++) m[q] = x + 8'(q); if (n == 0) return x ^ (y >> 1); if (n[0]) begin if (y[n]) begin w[{n[0],2'b0} +: 4] = m[2]; v[y[2:0]] = w; end else begin w[y[1:0] +: 4] = T[3'(n)]; end end else begin m[x[1:0]][3:0] = ((v >> 1) >> n); m[x[1:0]][3:0] = m[2]; end v = f(((8'd103 & m[n[1:0]]) >> 1), m[2][0], n - 3'd1); if (y[n]) return T[3'(n)]; for (int i0=0; i0<2; i0++) begin if (x < y) break; if (8'(i0) == T[x[2:0]]) break; y = x[0]; end return ((m[n[1:0]] | y) | 8'(n)); endfunction
logic [7:0] k, h, s; logic [7:0] ar[2];
always_comb begin k = f(a, s, {2'b0, c[0]});  end
always @(posedge clk) begin h = f(a, b, {2'b0, c[0]});  s <= h ^ k;  end
wire [7:0] l = 0;
assign y = {k, h, s, l, ar[0], ar[1]};
endmodule

module case_999530174(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [40:0] o_w0_y0_0, output [40:0] o_w0_v0_0, output [40:0] o_w0_y0_1, output [40:0] o_w0_v0_1, output [40:0] o_w0_y0_2, output [40:0] o_w0_v0_2, output [7:0] o_w0_r0, output [8:0] o_w0_r1, output [7:0] o_w0_r2, output [7:0] o_w0_r3, output [47:0] o_w1_y);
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
  wire [7:0] w0_r0;
  wire [8:0] w0_r1;
  wire [7:0] w0_r2;
  wire [7:0] w0_r3;
  case_999530174_u0 u0(.clk(gate2), .a(bus0[12:12]), .d(bus0[14:7] ^ {d, e}), .e(bus0[9:2] ^ {d, e}), .y0_0(w0_y0_0), .v0_0(w0_v0_0), .y0_1(w0_y0_1), .v0_1(w0_v0_1), .y0_2(w0_y0_2), .v0_2(w0_v0_2), .r0(w0_r0), .r1(w0_r1), .r2(w0_r2), .r3(w0_r3));
  wire [302:0] bus1 = {w0_y0_0, w0_v0_0, w0_y0_1, w0_v0_1, w0_y0_2, w0_v0_2, w0_r0, w0_r1, w0_r2, w0_r3, bus0};
  wire [47:0] w1_y;
  case_999530174_u1 u1(.clk(gate), .a(bus1[224:217]), .b(bus1[169:162]), .c(bus1[228:221]), .y(w1_y));
  wire some1 = w1_y[0];
  assign o_w0_y0_0 = w0_y0_0;
  assign o_w0_v0_0 = w0_v0_0;
  assign o_w0_y0_1 = w0_y0_1;
  assign o_w0_v0_1 = w0_v0_1;
  assign o_w0_y0_2 = w0_y0_2;
  assign o_w0_v0_2 = w0_v0_2;
  assign o_w0_r0 = w0_r0;
  assign o_w0_r1 = w0_r1;
  assign o_w0_r2 = w0_r2;
  assign o_w0_r3 = w0_r3;
  assign o_w1_y = w1_y;
endmodule
