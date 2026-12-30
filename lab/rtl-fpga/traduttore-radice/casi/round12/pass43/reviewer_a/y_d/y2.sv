module y2(input clk, input [3:0] s, input [7:0] x, output logic [15:0] y); for (genvar k=0;k<4;k++) always_ff @(posedge clk) if (x[k]) y[(s & 4'd12) | (k ^ 1)] <= x[k+4]; endmodule
