// top=t
module t(input clk, input [7:0] a, b, input sel, output logic [7:0] y);
 wire [8:0] c; assign c[0]=1'b0;
 for (genvar i=0;i<8;i++) assign c[i+1] = (a[i]&b[i]) | (c[i]&(a[i]^b[i]));
 always_comb begin y = a; if (sel) for (int i=0;i<8;i++) if (c[i]) y[i] = ~y[i]; end
endmodule
