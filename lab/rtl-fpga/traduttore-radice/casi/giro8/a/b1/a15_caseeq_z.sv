module a15_caseeq_z(input clk, input [3:0] a, output reg z, output reg y, output reg w);
always @(posedge clk) begin z <= (a === 4'bzzzz); y <= (a[1] !== 1'bx); w <= (a[2] === 1'bz) ? a[0] : a[1]; end
endmodule
