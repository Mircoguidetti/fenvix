//C clk=2
module case_2045000048_s #(parameter W = 4, parameter [W-1:0] P = 3, parameter Q = 0) (input c, r_n, en, input [W-1:0] a, output reg [W-1:0] o);
  function automatic [W-1:0] f1(input [W-1:0] x, y); reg [W-1:0] u; begin u = x; for (int k = 0; k < Q + 1; k++) u = {u[W-2:0], ^(u & y)}; f1 = u; end endfunction
  task automatic tk(input [W-1:0] x, inout [W-1:0] y, input g); reg [W-1:0] u; begin u = y + x; if (g) y = u ^ P; else y = {u[0], u[W-1:1]}; end endtask
  always_latch if (en) o = a ^ P;
endmodule
module case_2045000048(input clk, input rst_n, input [3:0] a, b, input [2:0] en, output [3:0] y, output reg [3:0] q, output [2:0] z);
  wire [3:0] w [0:3];
  assign w[0] = a ^ b;
  case_2045000048_s  s0 (.c(clk), .r_n(rst_n), .en(en[0] & ^b), .a(w[0]), .o(w[1]));
  case_2045000048_s #(.P(1 + 1)) s1 (.c(clk), .r_n(rst_n), .en(en[1]), .a(w[0]), .o(w[2]));
  case_2045000048_s #(.P(2 + 1)) s2 (.c(clk), .r_n(rst_n), .en(en[2] & ^b), .a(w[0]), .o(w[3]));
  assign y = w[3] ^ w[1]; always @(posedge clk or negedge rst_n) if (!rst_n) q <= 1; else q <= y;
  assign z = s0.o; endmodule
