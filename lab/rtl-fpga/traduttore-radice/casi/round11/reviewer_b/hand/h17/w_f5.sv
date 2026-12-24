//C clk=2
module w_f5(input clk, input [3:0] d, input [3:0] e, output reg [3:0] y); reg [3:0] t; always @(posedge clk) begin if (d[0]) t = e; y <= t; end endmodule
