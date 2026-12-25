// no comment of Verilator: a loop of more than 64 rounds stays a loop
module t(input clk, input [99:0] d, input [99:0] en, output logic [99:0] y);
  logic [99:0] drv; wire [99:0] bus = drv;
  always_comb for (int i = 0; i < 100; i++) begin y[i] = bus[i] & en[i]; drv[i] = d[i]; end
endmodule
