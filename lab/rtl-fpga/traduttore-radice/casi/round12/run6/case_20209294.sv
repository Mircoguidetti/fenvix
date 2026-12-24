module case_20209294_u0(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [2:0] p); // verilator no_inline_module

  wire b1 = (~en);
  wire r2 = rst_n | sel;
  wire mclk3 = sel ? clk : clk;
  reg [5:0] mem4 [0:4]; wire [3:0] mem4_a = (e + 6'd63); wire [3:0] mem4_b = (d[1] ? e : e);
  always @(posedge clk) if (en) mem4[mem4_a] <= (d ^ e);
  wire [5:0] rd5 = mem4[mem4_b];
  reg [5:0] q6;
  always @(posedge mclk3) if (b1) q6 <= rd5;
  reg hold8; always @(negedge clk) hold8 <= (rd5[5] ^ q6[2]); wire gclk7 = clk & hold8;
  reg [5:0] q9 = 6'd63;
  always @(posedge clk) if (d[5]) q9 <= (q6[0] ? q9 : d); else q9 <= (q9 & 6'd0);
  reg hold11; always @* if (!clk2) hold11 = sel; wire gclk10 = clk2 & hold11;
  reg [5:0] q12 = 6'h2a;
  always @(posedge clk) if (q9[2]) q12 <= (q12 | d); else q12 <= q6;
  reg [5:0] l13; always_latch if (clk2 & b1) l13 = (q12 | d);
  reg [1:0] r14_s; always @(posedge gclk7 or negedge r2) if (!r2) r14_s <= 0; else r14_s <= {r14_s[0], 1'b1}; wire r14 = r14_s[1];
  reg hold16; always @* if (!clk2) hold16 = b1; wire gclk15 = clk2 & hold16;
  reg [5:0] l17; always @* if (!b1) l17 = (d & 6'd63);
  reg [5:0] q18;
  always @(posedge gclk10 or negedge rst_n or negedge r14) if (!rst_n) q18 <= 6'd5; else if (!r14) q18 <= 6'd5; else if (en) q18 <= (b1 ? l17 : q12);
  assign o = {rd5, q6, q9, q12, l13, l17, q18}; assign p = {en, sel, b1};
endmodule

module case_20209294(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [158:0] o);
  reg open; always @* if (!clk) open = en; wire gate = clk & open;
  wire [23:0] bus0 = {d, e};
  wire [41:0] w0_o;
  wire [2:0] w0_p;
  case_20209294_u0 u0(.clk(clk), .clk2(gate), .rst_n(bus0[10]), .en(bus0[10:10]), .sel(bus0[10:10]), .d(bus0[14:9]), .e(bus0[10:5] ^ {d, e}), .o(w0_o), .p(w0_p));
  wire some0 = w0_o[0];
  wire [68:0] bus1 = {w0_o, w0_p, bus0};
  wire [41:0] w1_o;
  wire [2:0] w1_p;
  case_20209294_u0 u1(.clk(clk), .clk2(~clk), .rst_n(rst_n), .en(bus1[33:33]), .sel(bus1[64:64] ^ {d, e}), .d(bus1[51:46]), .e(bus1[32:27]), .o(w1_o), .p(w1_p));
  wire [113:0] bus2 = {w1_o, w1_p, bus1};
  wire [41:0] w2_o;
  wire [2:0] w2_p;
  case_20209294_u0 u2(.clk(clk), .clk2(clk), .rst_n(rst_n), .en(bus2[82:82] ^ {d, e}), .sel(bus2[6:6]), .d(bus2[64:59] ^ {d, e}), .e(bus2[53:48]), .o(w2_o), .p(w2_p));
  wire some2 = w2_o[0];
  assign o = {w2_o, w2_p, bus2};
endmodule
