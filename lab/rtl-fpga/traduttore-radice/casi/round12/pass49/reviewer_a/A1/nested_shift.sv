//TOP t
typedef struct packed {logic [2:0] x; struct packed {logic [1:0] hi; logic signed [1:0] f;} g;} s_t;
module t(input clk, input s_t s, input [2:-1] v, output logic y);
  always_ff @(posedge clk) y <= v[s.g.f <<< 1];
endmodule
