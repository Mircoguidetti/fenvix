module s #(parameter MODE = "FAST")(input clk, input [7:0] d, output logic [7:0] q);
  function automatic int f(input logic [31:0] x); case (x) "FAST": return 3; "SLOW": return 5; default: return 7; endcase endfunction
  localparam int L = f(MODE); assign q = d + L;
endmodule
module t(input clk, input [7:0] d, output [7:0] a, b, c); s u0(clk, d, a); s #("SLOW") u1(clk, d, b); s #(.MODE("XX")) u2(clk, d, c); endmodule
