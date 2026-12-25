`define UID (100 + `__LINE__)
`define NOTE(s) $display("%s:%0d: %s", `__FILE__, `__LINE__, s)
package lm_pkg;
  // identifiers of the error messages, as in many verification helpers
  localparam int ERR_BASE = `UID;
  function automatic void note(input string s); `NOTE(s); endfunction
endpackage
module lm(input logic clk, input logic [7:0] d, output logic [7:0] q);
  always_ff @(posedge clk) q <= d + 8'(lm_pkg::ERR_BASE);
endmodule
