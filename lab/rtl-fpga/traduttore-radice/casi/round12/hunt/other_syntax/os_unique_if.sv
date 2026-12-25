module os_unique_if(input clk, input [7:0] a, output logic [7:0] y); always_comb begin y = 0; unique if (a[0]) y = 1; else if (a[1]) y = 2; else if (a[2]) y = 3; end endmodule
