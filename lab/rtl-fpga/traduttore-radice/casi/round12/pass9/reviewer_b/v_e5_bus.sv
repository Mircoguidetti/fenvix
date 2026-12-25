// a register file port read back in the same always_comb through a module
module pass(input [7:0] i, output [7:0] o); assign o = i; endmodule
module t(input clk, input [7:0] d, input [2:0] n, output logic [7:0] y);
  logic [7:0] drv; wire [7:0] bus; pass p(drv, bus);
  always_comb begin y = 0; for (int i = 0; i < 8; i++) begin if (i >= int'(n)) y[i] = bus[i]; drv[i] = d[i]; end end
endmodule
