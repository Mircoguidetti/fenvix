module b01_eqz1(input clk, input [3:0] a, output reg w);
always @(posedge clk) w <= (a[2] === 1'bz);
endmodule
