module d4(input clk, input rst, input [2:0] i, input [7:0] d, input [3:0] we, output logic [31:0] y, z);
 logic [3:0][7:0] a, b; for (genvar g=0; g<4; g++) begin always_ff @(posedge clk or posedge rst) if (rst) for (int k=0;k<8;k++) a[g][k] <= g[0]; else if (we[g]) a[g][i] <= d[g]; always_comb begin b[g] = a[g]; b[g][i] = we[g]; end end
 assign y = a; assign z = b;
endmodule
