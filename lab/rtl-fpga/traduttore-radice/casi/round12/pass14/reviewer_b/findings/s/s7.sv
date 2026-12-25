module t_s7(input clk, input [7:0] d, output reg [7:0] q); //CLK clk=2
wire [7:0] #7 w = d; always @(posedge clk) q <= #20 w; endmodule
