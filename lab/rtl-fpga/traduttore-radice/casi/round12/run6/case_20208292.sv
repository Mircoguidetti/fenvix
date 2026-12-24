module case_20208292_u0(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [4:0] p); // verilator no_inline_module

  reg [5:0] l1; always @* if (clk) l1 = (e ^ d);
  reg [5:0] q2 = 6'd0;
  always @(posedge clk or negedge rst_n) if (!rst_n) q2 <= 6'h2a; else if (sel) q2 <= (d & 6'd5);
  reg f3 = 1; always @(posedge clk) f3 <= e[3];
  reg [5:0] mem4 [0:7]; wire [3:0] mem4_a = (d - 6'd0); wire [3:0] mem4_b = (sel ? e : l1);
  always @(posedge clk) if (sel) mem4[mem4_a] <= ((~en) ? e : l1);
  reg [5:0] rd5; always @(posedge clk) rd5 <= mem4[mem4_b];
  reg [5:0] l6; always @* if (en & l1[3]) l6 = l1;
  reg f7 = 0; always @(posedge clk or negedge f3) if (!f3) f7 <= 0; else f7 <= sel;
  reg [5:0] q8;
  always @(posedge clk) q8 <= (q8 - 6'd63);
  reg f9 = 1; always @(negedge clk or negedge f3) if (!f3) f9 <= 0; else f9 <= l6[3];
  wire mclk10 = f9 ? clk : ~clk;
  reg [5:0] q11;
  always_ff @(posedge mclk10 iff (~sel)) q11 <= q11;
  assign o = {l1, q2, rd5, l6, q8, q11}; assign p = {en, sel, f3, f7, f9};
endmodule

module case_20208292_u1(input clk, input rst, input rst_n, input [0:0] a, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [31:0] g, output reg [11:0] q0, output reg [0:0] q1, output reg signed [11:0] q2, output reg [19:0] q3);
  reg [9:0] n0; task automatic t0(input signed [5:0] x, output [9:0] o); begin o = x ^ 5'sd30; end endtask
  always @(posedge clk) begin t0((d[6:6] ^ (b[0:0] * a)), n0); q0 <= n0; end
  function automatic signed [11:0] f1(input [4:0] x, input [3:0] y); int j; reg signed [12:0] t; begin
    t = y; for (j = 0; j < 5; j = j + 1) t = t - j;
    if (x == y) f1 = t; else f1 = t - y; end endfunction
  always @(posedge clk) q1 <= f1(!((g - f)), ((d[7:2] >= 4) >= (d[5:3] == 3))) + f1(c, e);
  reg signed [17:0] m2 [0:3]; always @(posedge clk) begin if (g) m2[g[1:0]] <= (|(f) & (d[2:1] ? -4 : e[1:0])); q2 <= m2[e[1:0]]; end
  function automatic [7:0] f3(input [4:0] x, input [3:0] y); reg [4:0] j; reg [8:0] t; begin
    t = 0; for (j = 0; j < 5; j = j + 1) if (x[j]) t = t ^ (x << j);
    if (x < 2) f3 = t; else f3 = ~t; end endfunction
  always @(posedge clk) q3 <= f3(((b - f[7:5]) == (g + {f, b})), ((3 << 2) == -(7))) + f3(c, e);
endmodule

module case_20208292_u3(input clk, input rst, input rst_n, input [0:0] a, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [31:0] g, output reg [11:0] q0, output reg [32:0] q1, output reg [2:0] q2, output reg signed [7:0] q3);
  reg [3:0] r0;
  always @(negedge clk) r0[2:0] <= (a ? -2 : a);
  always @(posedge clk) q0 <= r0;
  reg [6:0] r1 = 7'd52;
  always @(negedge clk) if (d[3]) r1 <= a; else if (a) r1 <= r1 + 1;
  always @(posedge clk) q1 <= r1;
  reg signed [4:0] x2, y2; always @(posedge clk) begin x2 = ((a >>> 2) & 4'd6); if (5'sd7) x2[3:0] = (4'd8 != ^(e)); y2 = x2 + (!(x2) >>> 0); q2 <= y2; end
  wire [0:0] h3; wire signed [2:0] l3; assign {h3, l3} = a;
  always @(negedge clk) q3 <= h3 < l3;
endmodule

module case_20208292(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [206:0] o);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [35:0] w0_o;
  wire [4:0] w0_p;
  case_20208292_u0 u0(.clk(clk), .clk2(half), .rst_n(late[1]), .en(bus0[15:15]), .sel(bus0[2:2]), .d(bus0[9:4]), .e(bus0[14:9]), .o(w0_o), .p(w0_p));
  wire [64:0] bus1 = {w0_o, w0_p, bus0};
  wire [11:0] w1_q0;
  wire [0:0] w1_q1;
  wire [11:0] w1_q2;
  wire [19:0] w1_q3;
  case_20208292_u1 u1(.clk(half), .rst(~rst_n), .rst_n(late[1]), .a(bus1[22:22]), .b(bus1[43:40]), .c(bus1[30:27]), .d(bus1[58:51]), .e(bus1[19:12]), .f(bus1[48:36]), .g(bus1[52:21]), .q0(w1_q0), .q1(w1_q1), .q2(w1_q2), .q3(w1_q3));
  wire [109:0] bus2 = {w1_q0, w1_q1, w1_q2, w1_q3, bus1};
  wire [35:0] w2_o;
  wire [4:0] w2_p;
  case_20208292_u0 u2(.clk(clk), .clk2(clk), .rst_n(rst_n), .en(bus2[83:83]), .sel(bus2[8:8]), .d(bus2[12:7] ^ {d, e}), .e(bus2[44:39]), .o(w2_o), .p(w2_p));
  wire some2 = w2_o[0];
  wire [150:0] bus3 = {w2_o, w2_p, bus2};
  wire [11:0] w3_q0;
  wire [32:0] w3_q1;
  wire [2:0] w3_q2;
  wire [7:0] w3_q3;
  case_20208292_u3 u3(.clk(some2), .rst(~late[1]), .rst_n(bus3[98]), .a(bus3[22:22] ^ {d, e}), .b(bus3[99:96]), .c(bus3[65:62]), .d(bus3[48:41]), .e(bus3[47:40]), .f(bus3[72:60] ^ {d, e}), .g(bus3[106:75]), .q0(w3_q0), .q1(w3_q1), .q2(w3_q2), .q3(w3_q3));
  assign o = {w3_q0, w3_q1, w3_q2, w3_q3, bus3};
endmodule
