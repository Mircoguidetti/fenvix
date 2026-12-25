// packages, interfaces, two instances with different parameters, function shared by a table and by a large process
package p; function automatic logic signed [31:0] dv(input logic signed [31:0] a, b); return a / b; endfunction endpackage
module s1(input clk, input signed [3:0] a, b, input signed [15:0] c, e, input [1:0] op, output logic signed [31:0] y, z);
  import p::*;
  always_comb case (op) 0: y = dv($signed({a, 28'd0}), 32'(b)); 1: y = 32'(a) * 32'(b); 2: y = 32'(a) - 32'(b); default: y = 32'(a ^ b) | 32'h100; endcase
  always_ff @(posedge clk) z <= dv($signed({c, 16'd0}), 32'(e));
endmodule
