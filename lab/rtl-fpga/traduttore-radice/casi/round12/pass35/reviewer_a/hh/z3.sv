module s #(parameter W = 4, parameter [W-1:0] P = 14, parameter Q = 2) (input en, input [W-1:0] a, output reg [W-1:0] o);
  function automatic [W-1:0] f1(input [W-1:0] x, y); reg [W-1:0] u; begin u = x; for (int k = 0; k < Q + 1; k++) u = {u[W-2:0], ^(u & y)}; f1 = u; end endfunction
  always_latch if (en) o = f1(a, P);
endmodule
module t(input [3:0] b, input en, output [3:0] y); wire [3:0] w; s #(4,13,1) s0 (.en(1'b1), .a(b), .o(w)); s #(.P(1+3)) s1 (.en(en), .a(w+b), .o(y)); endmodule
