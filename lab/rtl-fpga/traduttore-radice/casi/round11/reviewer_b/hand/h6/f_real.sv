//C clk=2
module f_real(input clk, input [7:0] a, output reg [7:0] y); real r; always @(posedge clk) begin r = a * 1.5; y <= r; end endmodule
