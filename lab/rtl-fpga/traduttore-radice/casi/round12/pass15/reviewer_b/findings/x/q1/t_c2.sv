module t_c2(input clk, we, input [3:0] a, input [7:0] d, output reg [7:0] q); reg [7:0] m [0:15]; always @(posedge clk) begin if (we) m[a] = d; q = m[a]; end endmodule
