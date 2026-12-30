module y4(input clk, input [1:0] s, input [7:0] x, output logic [15:0] y); for (genvar k=0;k<4;k++) always_ff @(posedge clk) if (x[k]) y[{s,2'b0} | 4'(k)] <= x[k+4]; endmodule
