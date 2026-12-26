module t(input clk, input [7:0] op, output logic [1:0] y, w);
  function automatic [3:0] lo(input [7:0] x); return x[3:0]; endfunction
  function automatic [3:0] hi(input [7:0] x); return x[7:4]; endfunction
  always_comb begin y = 0; unique if (lo(op) == 1) y = 1; else if (hi(op) == 2) y = 2; end
  assign w = op[3:0] == 1 ? 1 : op[7:4] == 2 ? 2 : 0;
endmodule
