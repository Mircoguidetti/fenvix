// same, icg cell instance and enable from a 1-bit register pipeline as packed vector with wire bit 0
module cg(input clk,en, output g); logic q; always_latch if (~clk) q=en; assign g=q&clk; endmodule
module l2(input clk, input v, input [31:0] d, output logic [31:0] q); logic [3:0] vp; logic [31:0] s [0:3]; wire [3:0] g; assign vp[0]=v; always_ff @(posedge clk) vp[3:1]<=vp[2:0]; assign s[0]=d;
 for (genvar i=0;i<3;i++) begin cg c(clk,vp[i],g[i]); always_ff @(posedge g[i]) s[i+1]<=s[i]+32'(i); end assign q=s[3]; endmodule
