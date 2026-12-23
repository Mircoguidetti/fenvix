module pezzi(input clk, input a, input [3:0] b, input [15:0] d, output reg [1:0] q);
reg [3:0] n = 4'd9;
always @(posedge clk) if (a && b == 4'd7) n[1:0] <= d[1:0];
always @(posedge clk) q <= (d == 16'hA53C) ? n[3:2] ^ n[1:0] : 2'd0;
endmodule
