module t(input clk, input [4095:0] v, input [$clog2(4096)-1:0] s, output logic [1023:0] y); for (genvar g=0;g<1024;g++) begin : x always_comb y[g] = ^v[(s + g*4) % 4096 +: 4]; end endmodule
