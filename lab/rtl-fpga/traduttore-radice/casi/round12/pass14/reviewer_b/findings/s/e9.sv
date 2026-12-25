module t_e9(input clk, input [7:0] d, output reg [7:0] q); //CLK clk=2
always @(posedge clk) begin q = d; #1 q = q + 1; end endmodule
