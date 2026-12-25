module t_str(input clk, input [15:0] a, output reg [31:0] y, z, w, k, q);
  function [15:0] r(input [15:0] x); return {<<{x}}; endfunction
  assign y = r(a);
  assign z = {16'({<<{a}})};
  assign w = a[0] ? 16'({<<{a}}) : 16'd0;
  assign k = $unsigned({<<{a}});
  always_comb begin q = 0; q = q | 16'({<<4{a}}); end
endmodule
