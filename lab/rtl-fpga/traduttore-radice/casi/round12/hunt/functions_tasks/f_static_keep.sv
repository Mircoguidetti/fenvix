module f_static_keep(input clk, input [3:0] d, input c, output logic [3:0] o);
  function [3:0] acc(input [3:0] x); reg [3:0] t; begin if (x[0]) t = x; acc = t; end endfunction
  always_ff @(posedge clk) o <= acc(d);
endmodule
