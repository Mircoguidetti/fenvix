module Mu6(input c, input [5:0] x, output [5:0] y, output k);
endmodule
module case_8003987_u0(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [5:0] p);
  reg [5:0] m1;  
  reg [5:0] q2;
  always @(negedge clk) if ((sel & (~sel))) q2 <= (e[2] ? e : m1); else q2 <= ((~sel) ? q2 : m1);
  wire [3:0] k3;
  assign k3[3] = d[4] ^ k3[2];
  assign k3[1] = q2[1] ^ k3[0];
  assign k3[2] = (~sel) | k3[1];
  wire [5:0] u6_y; wire u6_k; Mu6 u6(.c(clk), .x(q2), .y(u6_y), .k(u6_k));
  reg a7 = 0; 
  reg [5:0] q11;
  assign o = {q11}; assign p = {k3[3], u6_k, a7};
endmodule
module case_8003987_u1(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [2:0] p);
  reg [5:0] q2 = 6'h2a;
  reg [5:0] q4 = 6'd5;
  reg a5 = 0; reg [5:0] q6; always @(posedge clk2) begin a5 = en; q6 <= (d + q4); end
  reg [5:0] t7; always @(posedge a5) t7 = (q2 - 6'd0);
endmodule
module case_8003987(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [148:0] o);
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk | ~open2;
  wire [23:0] bus0 = {d};
  wire [5:0] w0_p;
  case_8003987_u0 u0(.clk(clk), .clk2(clk2), .rst_n(bus0[3]), .en(bus0[5:5] ^ {e}), .sel(bus0[8:8]), .d(bus0[20:15] ^ {e}), .e(bus0[20:15]), .o(w0_o), .p(w0_p));
  wire [71:0] bus1 = {w0_p, bus0};
  case_8003987_u1 u1(.clk(half), .clk2(gate2), .rst_n(bus1[65]), .en(bus1[26:26] ^ {e}), .sel(bus1[23:23]), .d(bus1[71:66]), .e(bus1[46:41] ^ {e}), .o(w1_o), .p(w1_p));
endmodule
