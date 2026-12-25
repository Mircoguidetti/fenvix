module aa2(input clk, input [2:0] a, output logic [3:0] y);
 wire [3:0] w [0:3]; assign w[0] = 0; genvar g; generate for (g=1; g<4; g=g+1) begin:l assign w[g] = w[g-1] + a; end endgenerate
 always_ff @(posedge clk) y <= y + w[3];
endmodule
