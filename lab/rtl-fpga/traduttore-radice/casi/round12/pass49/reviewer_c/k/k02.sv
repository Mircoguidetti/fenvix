//C k02 clk=2
// functions in a parameterised virtual class, bound assertions, elaboration checks, covers
virtual class ops #(parameter int W = 8, parameter type T = logic signed [W-1:0]);
  static function automatic T sat(input logic signed [2*W-1:0] x); localparam logic signed [2*W-1:0] M = (1 <<< (W-1)) - 1; if (x > M) return T'(M); if (x < -M - 1) return T'(-M - 1); return T'(x); endfunction
  static function automatic T add(input T a, b); return sat((2*W)'(a) + (2*W)'(b)); endfunction
endclass
module chk #(parameter W = 8)(input clk, rst_n, v, r, input [W-1:0] d); 
  property st; @(posedge clk) disable iff (!rst_n) v && !r |=> v; endproperty
  a1: assert property (st) else $error("x"); c1: cover property (@(posedge clk) v && r);
endmodule
module k02 #(parameter W = 8, N = 4)(input clk, rst_n, v, input signed [N-1:0][W-1:0] a, b, output logic signed [N-1:0][W-1:0] s, output logic signed [15:0] t, output logic o, input r);
  if (N % 2) $error("odd"); initial assert (W >= 4) else $fatal(1, "W");
  for (genvar i = 0; i < N; i++) always_ff @(posedge clk) if (v) s[i] <= ops#(W)::add(a[i], b[i]);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin t <= '0; o <= 0; end else begin o <= v | (o & ~r); t <= ops#(16)::add(t, 16'($signed(s[0]))); assert (!(v && $isunknown(a))) else $warning("u"); end
endmodule
bind k02 chk #(8) u_chk (.clk, .rst_n, .v(o), .r(r), .d(s[0]));
