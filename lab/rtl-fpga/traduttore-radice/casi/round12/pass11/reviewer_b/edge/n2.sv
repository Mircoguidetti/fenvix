// top=t
module t(input clk, input [71:0] d, input [6:0] s, output logic [63:0] q); logic [71:0] r; always_ff @(posedge clk) r<=d; wire [6:0] y=r[70:64]^s; logic [63:0] f; always_comb for (int i=0;i<64;i++) f[i]=y==i+1; assign q=r[63:0]^f; endmodule
