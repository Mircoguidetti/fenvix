module t(input clk, input [1023:0] v, input [$clog2(1024)-1:0] s, output logic [255:0] y); for (genvar g=0;g<256;g++) begin : x always_comb y[g] = ^v[(s + g*4) % 1024 +: 4]; end endmodule
