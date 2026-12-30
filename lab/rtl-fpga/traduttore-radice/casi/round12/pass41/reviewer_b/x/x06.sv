module x06(input logic clk, input logic [15:0] a, output logic [15:0] y, z); always_comb begin for (int i=0;i<4;i++) y[4*i +: 4] = a[15-4*i -: 4]; z = {<<4{a}}; end
endmodule
