module t(input clk, input [7:0] d, input [7:0] en, output logic [7:0] y);
  logic [7:0] drv; wire [7:0] bus = drv;
  always_comb begin y = bus & en; drv = d; end
endmodule
