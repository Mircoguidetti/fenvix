module f8(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 struct packed {logic v; logic [6:0] x;} s; always_comb begin s.v = en; s.x = 0; if (s.v) s.x = d[6:0]; end
 assign o = s;
endmodule
