//C c08 clk=4@1,ck2=2@0
// two clocks, clock mux glitch free, divided clocks, toggles crossing, handshake
module c08(input clk, ck2, rst_n, sel, input [7:0] d, input v, output logic r, output logic [7:0] q, output logic qv, output logic [7:0] c, output logic [3:0] dv, output logic [7:0] g);
  logic s1a, s1b, s2a, s2b, ck; 
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) s1a <= 0; else s1a <= ~sel & ~s2b; always_ff @(negedge clk or negedge rst_n) if (!rst_n) s1b <= 0; else s1b <= s1a;
  always_ff @(posedge ck2 or negedge rst_n) if (!rst_n) s2a <= 0; else s2a <= sel & ~s1b; always_ff @(negedge ck2 or negedge rst_n) if (!rst_n) s2b <= 0; else s2b <= s2a;
  assign ck = (clk & s1b) | (ck2 & s2b);
  always_ff @(posedge ck or negedge rst_n) if (!rst_n) c <= 0; else c <= c + 1;
  logic t, a, ta, tb, tc, aa, ab; logic [7:0] h;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin t <= 0; h <= 0; {aa, ab} <= 0; end else begin {ab, aa} <= {aa, a}; if (v & r) begin t <= ~t; h <= d; end end
  assign r = t == ab;
  always_ff @(posedge ck2 or negedge rst_n) if (!rst_n) begin {ta, tb, tc} <= 0; qv <= 0; q <= 0; a <= 0; end else begin {tc, tb, ta} <= {tb, ta, t}; qv <= tc ^ tb; if (tc ^ tb) begin q <= h; a <= tb; end end
  logic d2, d4; always_ff @(posedge ck2 or negedge rst_n) if (!rst_n) d2 <= 0; else d2 <= ~d2; always_ff @(posedge d2 or negedge rst_n) if (!rst_n) d4 <= 0; else d4 <= ~d4; always_ff @(posedge d4 or negedge rst_n) if (!rst_n) dv <= 0; else dv <= dv + 1;
  always_ff @(posedge d2) g <= c;
endmodule
