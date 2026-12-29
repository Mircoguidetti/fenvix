module t(input clk, input [2047:0] v, input [$clog2(2048)-1:0] s, output logic [511:0] y); for (genvar g=0;g<512;g++) begin : x always_comb y[g] = ^v[(s + g*4) % 2048 +: 4]; end endmodule
