module t(input clk, input [2:0] n, input [2:0] k, input [7:0] d, output reg [7:0] y); wire [9:2] v=d; always @(posedge clk) casez(v[n+k]) 1'b1: y<=y+1; default: y<=y-k; endcase endmodule
