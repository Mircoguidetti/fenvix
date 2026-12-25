// piece gpart
module case_999530654_u0(input clk, input [7:0] a, input [7:0] b, input [3:0] s, output reg [7:0] q0, output reg [7:0] q1, output reg [7:0] q2, output [3:0] z);
  reg [7:0] t; integer i; assign z = t[3:0];
  always @* begin t[3:0] = {4{s[2]}}; for (i = 0; i < 4; i = i + 1) t[i] = t[i] ^ a[0]; q0 = t[s[1:0]]; if (s[2]) t[3:3] = a[0:0]; q1 = (s[2] ? t : a); t[2:2] = b[0:0]; q2 = ~t; t[2:1] = b[1:0]; end
endmodule

module case_999530654(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [7:0] o_w0_q0, output [7:0] o_w0_q1, output [7:0] o_w0_q2, output [3:0] o_w0_z, output [7:0] o_w1_q0, output [7:0] o_w1_q1, output [7:0] o_w1_q2, output [3:0] o_w1_z);
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk | ~open2;
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [7:0] w0_q0;
  wire [7:0] w0_q1;
  wire [7:0] w0_q2;
  wire [3:0] w0_z;
  case_999530654_u0 u0(.clk(clk2), .a(bus0[8:1] ^ {d, e}), .b(bus0[21:14] ^ {d, e}), .s(bus0[3:0]), .q0(w0_q0), .q1(w0_q1), .q2(w0_q2), .z(w0_z));
  wire some0 = w0_q0[0];
  wire [51:0] bus1 = {w0_q0, w0_q1, w0_q2, w0_z, bus0};
  wire [7:0] w1_q0;
  wire [7:0] w1_q1;
  wire [7:0] w1_q2;
  wire [3:0] w1_z;
  case_999530654_u0 u1(.clk(clk), .a(bus1[51:44]), .b(bus1[10:3]), .s(bus1[7:4]), .q0(w1_q0), .q1(w1_q1), .q2(w1_q2), .z(w1_z));
  wire some1 = w1_q0[0];
  assign o_w0_q0 = w0_q0;
  assign o_w0_q1 = w0_q1;
  assign o_w0_q2 = w0_q2;
  assign o_w0_z = w0_z;
  assign o_w1_q0 = w1_q0;
  assign o_w1_q1 = w1_q1;
  assign o_w1_q2 = w1_q2;
  assign o_w1_z = w1_z;
endmodule
