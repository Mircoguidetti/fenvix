//C clk=2
module case_2045000059_s #(parameter W = 4, parameter [W-1:0] P = 14, parameter Q = 2) (input c, r_n, en, input [W-1:0] a, output reg [W-1:0] o);
  function automatic [W-1:0] f1(input [W-1:0] x, y); reg [W-1:0] u; begin u = x; for (int k = 0; k < Q + 1; k++) u = {u[W-2:0], ^(u & y)}; f1 = u; end endfunction
  task automatic tk(input [W-1:0] x, inout [W-1:0] y, input g); reg [W-1:0] u; begin u = y + x; if (g) y = u ^ P; else y = {u[0], u[W-1:1]}; end endtask
  always_latch if (en) o = f1(a, P);
endmodule
module case_2045000059(input clk, input rst_n, input [3:0] a, b, input [1:0] en, output [3:0] y, output reg [3:0] q, output [1:0] z);
  wire [2:0][3:0] w;
  assign w[0] = q;
  case_2045000059_s #(4, 13, 1) s0 (.c(clk), .r_n(1'b1), .en(1'b1), .a(w[0] + b), .o(w[1]));
  case_2045000059_s #(.P(1 + 3)) s1 (.c(clk), .r_n(1'b1), .en(en[1]), .a(w[1] + b), .o(w[2]));
  assign y = w[2] ^ w[1]; always @(posedge clk or negedge rst_n) if (!rst_n) q <= 1; else q <= q + b;
  reg [1:0] zz; assign z = zz; always_comb for (int k = 0; k < 2; k++) zz[k] = ^w[k]; endmodule
