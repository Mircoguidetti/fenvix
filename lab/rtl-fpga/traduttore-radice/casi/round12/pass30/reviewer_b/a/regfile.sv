// t - clk=2
module t(input clk, input [2:0] we, input [14:0] wa, input [95:0] wd, input [9:0] ra, output [63:0] rd, output reg [31:0] parity);
 reg [31:0] x [31:1]; genvar i; generate for(i=0;i<2;i=i+1) begin:r wire [4:0] a = ra[5*i+:5]; assign rd[32*i+:32] = a==0 ? 32'd0 : (we[0] && wa[4:0]==a) ? wd[31:0] : x[a]; end endgenerate
 integer k; always @(posedge clk) begin for(k=2;k>=0;k=k-1) if (we[k] && wa[5*k+:5]!=0) x[wa[5*k+:5]] <= wd[32*k+:32]; for(k=1;k<32;k=k+1) parity[k] <= ^x[k]; parity[0]<=1'b0; end
endmodule
