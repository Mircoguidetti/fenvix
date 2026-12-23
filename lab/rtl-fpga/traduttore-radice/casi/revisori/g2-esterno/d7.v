module t(input clk, input [3:0] d, input en, output reg q, output reg r); 
 always @(posedge clk) begin q <= (d == 4'b1z0z); r <= (d === 4'b1z0z); end endmodule
