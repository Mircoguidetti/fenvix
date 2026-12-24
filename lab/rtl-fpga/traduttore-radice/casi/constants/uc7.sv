module uc7(input clk, input a, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
enum logic [7:0] {A = '1, B = 8'd4 / 3, C = 2'b11 + 2'b11} x; always @(posedge clk) begin x <= A; q <= (x == A ? B : C) + d; end
endmodule
