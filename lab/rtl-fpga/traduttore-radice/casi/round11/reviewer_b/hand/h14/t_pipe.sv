//C clk=2
module t_pipe(input clk, input [7:0] d, output reg [95:0] p); integer i; always @(posedge clk) begin p[7:0] <= d; for (i = 1; i < 12; i = i + 1) p[8*i +: 8] <= p[8*(i-1) +: 8] + i; end endmodule
