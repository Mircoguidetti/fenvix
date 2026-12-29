module t(input clk, input [15:0] d, output logic [15:0] y, z); always_comb begin {<<4{y}} = d; z = {<<8{d}}; end endmodule
