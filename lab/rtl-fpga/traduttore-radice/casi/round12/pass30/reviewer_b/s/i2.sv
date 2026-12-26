// t - clk=2
module t(input clk, input [1:0] m, input [7:0] a, input rn, output reg [7:0] q); reg r; always @(*) case(m) 0: r=rn; 1: r=a[0]|rn; 2: r=rn; 3: r=1; endcase always @(posedge clk or negedge r) if(!r) q<=0; else q<=q+a; endmodule
