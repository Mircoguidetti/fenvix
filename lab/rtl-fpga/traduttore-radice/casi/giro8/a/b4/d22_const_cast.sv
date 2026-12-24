module d22_const_cast(input clk, input [7:0] b, output reg [15:0] q, r); localparam int N = 5; always @(posedge clk) begin q <= b + N'(7'h7f) + 3'(9) - 4'(-3); r <= {8'(N), b} + signed'(4'hE) + (N)'(b); end
endmodule
