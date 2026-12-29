module s #(parameter string MODE = "FAST")(input clk, input [7:0] d, output logic [7:0] q);
  function automatic int f(input string x); case (x) "FAST": return 3; "SLOW": return 5; default: return 7; endcase endfunction
  localparam int L = f(MODE);
  generate case (MODE) "FAST": assign q = d + L; "SLOW": assign q = d - L; default: assign q = L; endcase endgenerate
endmodule
module t(input clk, input [7:0] d, output [7:0] a, b, c); s u0(clk, d, a); s #("SLOW") u1(clk, d, b); s #(.MODE("XX")) u2(clk, d, c); endmodule
