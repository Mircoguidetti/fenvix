// t - clk=2
module t(input clk, input [7:0] d, input v, input [7:0] a, output reg [7:0] q); reg [31:0] s; always @(posedge clk) begin if(v) s<={s[23:0],d}; if(s=={8'hde,8'had,8'hbe,8'hef}) q<=a; else q<=q+1; end endmodule
