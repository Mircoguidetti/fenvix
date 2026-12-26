module t_f1(input clk, input [7:0] a, output logic [7:0] o, p); // short circuit with function changing
  logic [7:0] t; function logic f(input [7:0] x); t = t + 1; f = x[0]; endfunction
  always_comb begin t = a; o = 0; if (a[7] || f(a)) o = 1; p = t; end
endmodule
module t_f2(input clk, input [7:0] a, output logic [7:0] o, p);
  logic [7:0] t; function logic f(input [7:0] x); t = t + 1; f = x[0]; endfunction
  always_comb begin t = a; o = {7'd0, a[7] & f(a)}; p = t; end
endmodule
module t_f3(input clk, input [7:0] a, output logic [7:0] o, p);
  logic [7:0] t; function logic f(input [7:0] x); t = t + 1; f = x[0]; endfunction
  always_ff @(posedge clk) begin t = a; void'(f(a)); o <= {f(a), 7'(t)} ; p <= t; end
endmodule
module t_f4(input clk, input [7:0] a, output logic [7:0] o, p);
  logic [7:0] t; function logic f(input [7:0] x); t = t + 1; f = x[0]; endfunction
  localparam EN = 0; always_comb begin t = a; o = 0; if (EN & f(a)) o = 1; p = t; end
endmodule
module t_f5(input clk, input [7:0] a, output logic [7:0] o, p);
  logic [7:0] t; function logic f(input [7:0] x); t = t + 1; f = x[0]; endfunction
  localparam EN = 0; always_comb begin t = a; o = 0; if (EN && f(a)) o = 1; p = t; end
endmodule
module t_f6(input clk, input [7:0] a, output logic [7:0] o, p);
  logic [7:0] t; function logic [7:0] f(input [7:0] x); t = t + 1; f = x; endfunction
  localparam W = 4; always_comb begin t = a; o = 0; o[W-1:0] = f(a) >> 8; p = t; end
endmodule
module t_f7(input clk, input [7:0] a, output logic [7:0] o, p);
  logic [7:0] t; function logic [7:0] f(input [7:0] x); t = t + 1; f = x; endfunction
  always_comb begin t = a; o = 0; case (f(a) & 8'h0) 0: o = 1; default: o = 2; endcase p = t; end
endmodule
module t_f8(input clk, input [7:0] a, output logic [7:0] o, p);
  logic [7:0] t; task tk(input [7:0] x, output [7:0] y); t = t + 1; y = x; endtask logic [7:0] u;
  always_comb begin t = a; tk(a, u); o = 5; p = t; end
endmodule
module t_f9(input clk, input [7:0] a, output logic [7:0] o, p);
  logic [7:0] t; function logic [7:0] f(input [7:0] x); t = t + 1; f = x; endfunction
  always_comb begin t = a; o = f(a) * 0; p = t; end
endmodule
module t_fa(input clk, input [7:0] a, output logic [7:0] o, p);
  logic [7:0] t; function logic [7:0] f(input [7:0] x); t = t + 1; f = x; endfunction
  always_comb begin t = a; o = f(a) - f(a); p = t; end
endmodule
module t_fb(input clk, input [7:0] a, output logic [7:0] o, p);
  logic [7:0] t; function logic [7:0] f(input [7:0] x); t = t + 1; f = x; endfunction
  always_comb begin t = a; o = a[0] ? f(a) : f(a); p = t; end
endmodule
module t_fc(input clk, input [7:0] a, output logic [7:0] o, p);
  logic [7:0] t; function logic [7:0] f(input [7:0] x); t = t + 1; f = x; endfunction
  always_comb begin t = a; o = a[0] ? f(a) : 3; p = t; end
endmodule
module t_fd(input clk, input [7:0] a, output logic [7:0] o, p);
  logic [7:0] t; always_comb begin t = a; o = a[0] ? t++ : 3; p = t; end
endmodule
module t_fe(input clk, input [7:0] a, output logic [7:0] o, p);
  logic [7:0] t; always_comb begin t = a; o = 0; if (a[0] && t++ > 5) o = 1; if (a[1] || ++t > 7) o += 2; p = t; end
endmodule
module t_ff(input clk, input [7:0] a, output logic [7:0] o, p);
  logic [7:0] t; always_ff @(posedge clk) begin o <= a[0] && p++ == 3; end
endmodule
module t_fg(input clk, input [7:0] a, output logic [7:0] o, p);
  logic [7:0] t; always_comb begin t = a; o = 0; while (o < 5 && t++ < 100) o++; p = t; end
endmodule
module t_fh(input clk, input [7:0] a, output logic [7:0] o, p);
  logic [7:0] t; function logic f(input [7:0] x); t = t + 1; f = x[0]; endfunction
  always_comb begin t = a; o = a[0] -> f(a); p = t; end
endmodule
module t_fi(input clk, input [7:0] a, output logic [7:0] o, p);
  logic [7:0] t; function logic [7:0] f(input [7:0] x); t = t + 1; f = x; endfunction
  always_comb begin t = a; o = f(a) inside {1, 2, [5:9]}; p = t; end
endmodule
module t_fj(input clk, input [7:0] a, output logic [7:0] o, p);
  logic [7:0] t; function logic [7:0] f(input [7:0] x); t = t + 1; f = x; endfunction
  always_comb begin t = a; o = 0; o[f(a) & 7] = 1; o[f(a) & 7] ^= 1; p = t; end
endmodule
module t_fk(input clk, input [7:0] a, output logic [7:0] o, p);
  logic [7:0] t; function logic [7:0] f(input [7:0] x); t = t + 1; f = x; endfunction
  always_comb begin t = a; o = {<<{f(a)}}; o = o + $countones(f(a)) + $bits(f(a)); p = t; end
endmodule
