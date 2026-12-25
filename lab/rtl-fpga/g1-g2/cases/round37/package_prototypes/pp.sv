// items without a body before a macro that is used between two directives: a forward declaration, a DPI import
package pp_pkg;
`define PW 4
  typedef class item;
  import "DPI-C" function int abs(input int x);
  class item;
    function int get(); return 5; endfunction
  endclass
  localparam int P = `PW;
`undef PW
`define PW 7
endpackage
module pp(input logic clk, input logic [7:0] d, output logic [7:0] q);
  localparam logic [7:0] ADD = pp_pkg::P + `PW;
  initial q = 0;
  always @(posedge clk) q <= d + ADD;
endmodule
