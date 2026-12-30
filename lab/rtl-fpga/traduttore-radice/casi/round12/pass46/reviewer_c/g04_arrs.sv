// arrays through functions, tasks in always_ff, output arguments, packages with parameter arrays, streaming, multi-dimensional foreach
package pk; localparam int NB = 4; localparam logic signed [7:0] COEF [NB][3] = '{'{8'sd3, -8'sd5, 8'sd7}, '{-8'sd128, 8'sd127, 8'sd0}, '{8'sd1, 8'sd1, -8'sd1}, '{8'sd64, -8'sd64, 8'sd33}};
  typedef logic signed [15:0] v4_t [NB]; typedef enum logic [1:0] {A, B, C} k_e;
  function automatic v4_t fir(input logic signed [7:0] x [3], input logic [1:0] rot); foreach (fir[i]) begin fir[i] = '0; foreach (x[j]) fir[i] += x[j] * COEF[2'(i + rot)][j]; end endfunction
  function automatic void minmax(input v4_t v, output logic signed [15:0] lo, output logic signed [15:0] hi, output logic [1:0] at); lo = v[0]; hi = v[0]; at = 0; for (int i = 1; i < NB; i++) begin if (v[i] < lo) lo = v[i]; if (v[i] >= hi) begin hi = v[i]; at = 2'(i); end end endfunction
endpackage
module g04 import pk::*; (input logic clk, rst_n, en, input logic signed [7:0] d, input logic [1:0] rot, input k_e k, output logic signed [15:0] lo, hi, output logic [1:0] at, output logic [31:0] st, rv, output logic [63:0] flat, output logic [5:0] pop);
  logic signed [7:0] x [3]; v4_t y; logic signed [15:0] l, h; logic [1:0] a; logic [3:0][15:0] pack;
  task automatic push(input logic signed [7:0] v); for (int i = 2; i > 0; i--) x[i] <= x[i-1]; x[0] <= v; endtask
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) x <= '{default: '0}; else if (en) push(k == A ? d : k == B ? -d : d >>> 1);
  assign y = fir(x, rot); always_comb minmax(y, l, h, a); always_comb foreach (pack[i]) pack[i] = y[i];
  always_ff @(posedge clk) if (en) begin lo <= l; hi <= h; at <= a; st <= {<<4{pack[1:0]}}; rv <= {<<{pack[3:2]}}; flat <= {pack[0], pack[1], pack[2], pack[3]}; pop <= 6'($countones(pack[0])) + 6'($countones(pack[3][15:8])); end
endmodule
