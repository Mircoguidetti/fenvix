`define ONE 1
package t4_pkg;
  function automatic logic [7:0] f(input logic [1:0] s);
    f = 8'd0;
    case (s) // synopsys full_case parallel_case
      2'd0: f = 8'd1;
      2'd1: f = 8'd2 + `ONE;
    endcase
  endfunction
  function automatic logic [7:0] g(input logic [1:0] s);
    // Verilator lint_off WIDTH
    g = {6'd0, s} + `ONE;
  endfunction
endpackage
module t4(input logic clk, input logic [1:0] d, output logic [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= t4_pkg::g(d);
endmodule
