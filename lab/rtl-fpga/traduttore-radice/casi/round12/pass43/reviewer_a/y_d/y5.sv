module y5(input clk, input [3:0] s, input [7:0] x, output logic [31:0] y); for (genvar k=0;k<4;k++) always_ff @(posedge clk) if (x[k]) y[(((s & 4'd3) << 3) | (k<<1)) +: 2] <= x[k+:2]; endmodule
