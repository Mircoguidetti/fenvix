module case_20204937_u0(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [17:0] o, output [5:0] p);
  reg [5:0] l7; always_latch l7 = d;
  reg f8 = 1; 
  reg [5:0] q9;
  assign o = {l7, q9}; assign p = {f8};
endmodule
module case_20204937_u1(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [1:0] p); // verilator no_inline_module
  reg [5:0] l1; always_latch if (sel & (~en)) l1 = d;
  wire [5:0] w2 = d;
  wire [5:0] w6 = l1;
  reg [5:0] q8 = 6'd63;
  assign o = {w2, w6, q8}; assign p = {en, sel};
endmodule
module case_20204937(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [79:0] o);
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [17:0] w0_o;
  wire [5:0] w0_p;
  case_20204937_u0 u0(.clk(clk), .clk2(clk2), .rst_n(late[1]), .en(bus0[20:20] ^ {d, e}), .sel(bus0[13:13]), .d(bus0[11:6]), .e(bus0[21:16]), .o(w0_o), .p(w0_p));
  wire [47:0] bus1 = {w0_o, w0_p, bus0};
  wire [29:0] w1_o;
  case_20204937_u1 u1(.clk(clk), .clk2(clk2), .rst_n(late[1]), .en(bus1[39:39]), .sel(bus1[18:18]), .d(bus1[26:21]), .e(bus1[40:35]), .o(w1_o), .p(w1_p));
  assign o = {w1_o, w1_p, bus1};
endmodule
