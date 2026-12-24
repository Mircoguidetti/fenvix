//clk repeatx clk=2
module repeatx(input clk, input [2:0] n, input [7:0] a, output reg [7:0] q); always @(posedge clk) begin : bb reg [7:0] t; t = a; repeat (n) t = {t[6:0], t[7]}; q <= t; end endmodule
