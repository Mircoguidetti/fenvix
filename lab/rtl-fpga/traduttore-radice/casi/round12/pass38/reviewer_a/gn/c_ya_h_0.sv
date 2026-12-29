//C clk=2,ck2=6@1
module c_ya_h_0_s #(parameter W = 8, parameter [W-1:0] P = 2, parameter Q = 0) (input c, r_n, en, input [W-1:0] a, output reg [W-1:0] o);
  function automatic [W-1:0] f1(input [W-1:0] x, y); reg [W-1:0] u; begin u = x; for (int k = 0; k < Q + 1; k++) u = {u[W-2:0], ^(u & y)}; f1 = u - x; end endfunction
  task automatic tk(input [W-1:0] x, inout [W-1:0] y, input g); reg [W-1:0] u; begin u = y + x; if (g) y = u ^ P; else y = {u[0], u[W-1:1]}; end endtask
  reg [W-1:0] z; always @(posedge c) begin z = a ^ P; if (en) z = f1(z, o); o <= z; end
endmodule
module c_ya_h_0(input clk, input ck2, input rst_n, input [7:0] a, b, input [1:0] en, output [7:0] y, output reg [7:0] q, output [1:0] z);
  wire [2:0][7:0] w;
  assign w[0] = q;
  c_ya_h_0_s #(.P(0 + 2)) s0 (.c(clk), .r_n(rst_n), .en(q[0]), .a(w[0]), .o(w[1]));
  c_ya_h_0_s  s1 (.c(ck2), .r_n(rst_n), .en(q[0]), .a(w[1] + b), .o(w[2]));
  assign y = w[2] ^ w[1]; always @(posedge clk or negedge rst_n) if (!rst_n) q <= 1; else q <= y;
  assign z = s0.o; endmodule
