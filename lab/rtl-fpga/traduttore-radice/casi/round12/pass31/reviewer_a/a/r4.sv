module t(input clk, input [15:0] a, output logic [15:0] y);
  function [2:0] enc; input [5:0] v; integer i; begin enc = 0; for (i = 0; i < 6; i = i + 1) if (v[i]) enc = i; end endfunction
  localparam [2:0] A = enc(6'b010000); assign y = a ^ A;
endmodule
