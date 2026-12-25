// Round 31: a parameter with an enum type of a package, a signed one, and outputs with an enum type with a 2-state and
// a 4-state base that are not registers (genera.py --senza leaves them at X).
package enp_pkg;
  typedef enum bit [1:0] {A, B, C} b_t;
  typedef enum logic [1:0] {X0, X1, X2} l_t;
endpackage
module enp #(parameter enp_pkg::b_t INIT = enp_pkg::B, parameter signed [7:0] OFF = -8'sd3)
            (input logic clk, input enp_pkg::b_t d, output enp_pkg::b_t q, output logic signed [7:0] s,
             output enp_pkg::b_t cb, output enp_pkg::l_t cl);
  initial q = INIT;
  initial s = 8'sd0;
  always @(posedge clk) begin q <= d; s <= s + OFF; end
  assign cb = enp_pkg::b_t'(d ^ q);
  assign cl = enp_pkg::l_t'(d & q);
endmodule
