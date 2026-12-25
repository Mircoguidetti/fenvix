`define ANY(x) |x
package t13_pkg;
  function automatic logic [7:0] f(input logic [7:0] a, input logic [7:0] b);
    f = a |`ANY(b);
  endfunction
endpackage
module t13(input logic clk, input logic [7:0] d, output logic [7:0] q);
  initial q = 0;
  always @(posedge clk) q <= d + 8'd1;
endmodule
