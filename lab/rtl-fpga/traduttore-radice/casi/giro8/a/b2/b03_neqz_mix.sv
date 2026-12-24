module b03_neqz_mix(input clk, input [3:0] a, output reg w);
always @(posedge clk) w <= (a !== 4'b1zz0);
endmodule
