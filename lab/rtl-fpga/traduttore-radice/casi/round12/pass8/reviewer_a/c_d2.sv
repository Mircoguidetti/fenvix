module d2(input clk, input [2:0] i, input [1:0] j, input [31:0] d, input [3:0] we, output logic [31:0] y, z);
 logic [29:0] v; for (genvar g=0; g<2; g++) always_comb begin for (int r=0;r<15;r++) v[2*r+g] = d[r+g]; v[{i,1'(g)}] = we[g]; if (we[2]) v[{1'b1,i,1'(g)}] = 1; end
 assign y = v; assign z = v[i*2 +: 9];
endmodule
