// Ports with an enum type of a package: a registered output, an input, a typedef of the enum, an enum with a 2-state
// base and a constant output.
package enum_port_pkg;
  typedef enum logic [1:0] {IDLE, RUN, STOP} st_t;
  typedef st_t st2_t;
  typedef enum bit [2:0] {B0 = 3'd1, B1 = 3'd4} b_t;
endpackage
module enum_port(input logic clk, input enum_port_pkg::st_t d, input enum_port_pkg::b_t e,
                 output enum_port_pkg::st2_t p, output enum_port_pkg::b_t b, output enum_port_pkg::st_t k,
                 output logic [1:0] n);
  initial p = enum_port_pkg::RUN;
  initial b = enum_port_pkg::B1;
  initial n = 2'd0;
  assign k = enum_port_pkg::STOP;
  always @(posedge clk) begin
    p <= d;
    b <= e;
    n <= n + 2'd1;
  end
endmodule
