module w1_s(input [7:0] i, output [7:0] o); assign o = i + 8'd3; endmodule
module w1(input clk, input [7:0] a, b, input g, output logic [7:0] y, z, w, v, x);
  // the wire between two writes: through an instance, in an array, in a struct, in a loop, in a branch
  logic [7:0] n, u; w1_s s(.i(n), .o(u));
  always_comb begin n = a; y = n ^ u; n = b; end
  logic [7:0] m [2]; wire [7:0] um = m[0] + m[1];
  always_comb begin m[0] = a; m[1] = b; z = um ^ m[0]; m[0] = b; end
  struct packed {logic [3:0] h, l;} t; wire [3:0] ut = t.h ^ 4'd5;
  always_comb begin t = a; w = {ut, t.l}; t.h = b[3:0]; end
  logic [7:0] c; wire [7:0] uc = c * 8'd3;
  always_comb begin c = a; v = 0; for (int i = 0; i < 3; i++) begin v = v + uc; c = c + 1; end end
  logic [7:0] e; wire [7:0] ue = ~e;
  always_comb begin e = a; x = 0; if (g) x = ue; else x = e; if (b[0]) e = b; end
endmodule
