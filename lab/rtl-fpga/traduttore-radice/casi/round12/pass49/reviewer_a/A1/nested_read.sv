//TOP t
typedef struct packed {logic [2:0] x; struct packed {logic [1:0] hi; logic signed [1:0] f;} g;} s_t;
module t(input clk, input s_t s, input signed [1:0] q, input [8:1] v, output logic y);
  always_ff @(posedge clk) y <= v[2'(s.g.f - q)];
endmodule
