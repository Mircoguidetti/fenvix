
module x24(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
wire [15:0] p [4]; for (genvar g = 0; g < 4; g++) assign p[g] = b[g*2 +: 2] * a << (2 * g); assign r = p[0] + p[1] + p[2] + p[3]; assign q = 0;
endmodule
