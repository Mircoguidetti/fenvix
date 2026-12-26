module t_psum(input clk, input [7:0] a, output logic [3:0] o); logic [3:0] c [9]; assign c[0] = 0; for (genvar i=0;i<8;i++) assign c[i+1] = c[i] + a[i]; assign o = c[8]; endmodule
