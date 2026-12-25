// piece gcom
module case_999530431_u0(input clk, input [5:0] a, input [5:0] b, input [5:0] c, input [3:0] s, output [5:0] o, output [47:0] z);
  reg [5:0] r1;
  reg [5:0] q2;
  reg [5:0] q3;
  reg [5:0] t4;
  integer i4;
  reg [5:0] q5;
  reg [5:0] t6;
  reg [5:0] t7;
  integer i7;
  reg [5:0] r8;
  always @(posedge clk) if (s[2]) r1 <= c;
  always @* begin q2 = c; q3 = b; t4 = (~(c - c)); q2 = 6'd63; t4 = {t4[0:0], t4[5:1]}; if (!s[1]) begin case (s[1:0]) 0: begin t4 = 6'd32; q3 = (c - (c ^ (t4 & a))); end 1, 3: begin {q2[0], q2[5:1]} = q2; t4[5:5] = q2; end endcase if (s[1]) begin {q2[0], q2[5:1]} = {c[2:0], c[5:3]}; q3 = t4; end else begin {t4[0], q3[5:1]} = ((r1 | t4) ^ r1); {t4[0], q3[5:1]} = c; end end else begin case (s[1:0]) 0: begin {q2[0], q2[5:1]} = ((c ^ r1) & c); t4[5:1] = 6'd2; end 1, 3: begin {t4[0], t4[5:1]} = {c[3:0], c[5:4]}; t4 = 6'd62; end endcase if ((|b)) begin {q3[0], t4[5:1]} = (r1 << s[1:0]); {q2[0], q2[5:1]} = t4; end else begin {t4[0], t4[5:1]} = {r1[2:0], r1[5:3]}; {t4[0], t4[5:1]} = ((t4 | q3) - (b ^ t4)); {t4[0], t4[5:1]} = ((c + b) | (a - r1)); end end end
  always @* begin q5 = (a << s[2:0]); t6 = a; t7 = a; t7 = 6'd25; q5 = ((6'd41 - (q3 & t7)) | ((~q3) ^ (~q5))); t6 = {r1[4:0], r1[5:5]}; t6[s[1:0]] = s[0]; end
  always @(posedge clk) r8 <= ({q3[4:0], q3[5:5]} | (!s[2] ? 6'd26 : (q3 | b)));
  assign o = a ^ b ^ c ^ r1 ^ q2 ^ q3 ^ q5 ^ r8; assign z = {a, b, c, r1, q2, q3, q5, r8};
endmodule

module case_999530431(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [5:0] o_w0_o, output [47:0] o_w0_z, output [5:0] o_w1_o, output [47:0] o_w1_z);
  reg half = 0; always @(posedge clk) half <= ~half;
  wire [23:0] bus0 = {d, e};
  wire [5:0] w0_o;
  wire [47:0] w0_z;
  case_999530431_u0 u0(.clk(~clk), .a(bus0[18:13]), .b(bus0[14:9]), .c(bus0[22:17]), .s(bus0[8:5] ^ {d, e}), .o(w0_o), .z(w0_z));
  wire [77:0] bus1 = {w0_o, w0_z, bus0};
  wire [5:0] w1_o;
  wire [47:0] w1_z;
  case_999530431_u0 u1(.clk(clk2), .a(bus1[76:71] ^ {d, e}), .b(bus1[23:18] ^ {d, e}), .c(bus1[70:65]), .s(bus1[9:6]), .o(w1_o), .z(w1_z));
  wire some1 = w1_o[0];
  assign o_w0_o = w0_o;
  assign o_w0_z = w0_z;
  assign o_w1_o = w1_o;
  assign o_w1_z = w1_z;
endmodule
