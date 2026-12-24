module b02_eqz4(input clk, input [3:0] a, output reg w);
always @(posedge clk) w <= (a === 4'bzzzz);
endmodule
