module or1(input clk, input [31:0] x, input [7:0] s, output logic [15:0] y); // meet: k reaches bit 2
 for (genvar k = 3; k < 6; k++) always_ff @(posedge clk) if (x[k]) y[((s[3:0] & 4'd12) | k)] <= x[k+8]; endmodule
module or2(input clk, input [31:0] x, input [7:0] s, output logic [15:0] y);
 for (genvar k = 0; k < 2; k++) always_ff @(posedge clk) if (x[k]) y[{s[2:0],1'b0} | 4'(k)] <= x[k+8]; endmodule
module or3(input clk, input [31:0] x, input [7:0] s, output logic [15:0] y);
 for (genvar k = 0; k < 2; k++) always_ff @(posedge clk) if (x[k]) y[({s[2:0],1'b0} | 4'(k)) + 3] <= x[k+8]; endmodule
module or4(input clk, input [31:0] x, input [7:0] s, output logic [15:0] y);
 for (genvar k = 0; k < 4; k++) always_ff @(posedge clk) if (x[k]) for (int j = 0; j < 4; j++) y[(j << 2) | k] <= x[k+8+j]; endmodule
