module power_signed(input clk, input [3:0] a0, input [4:0] a1, input signed [7:0] a2, input signed [2:0] a3, output reg [3:0] p, output reg [7:0] q, output reg [4:0] r, output reg [3:0] s, output reg [3:0] t, output reg signed [5:0] u, output reg [15:0] v, output reg signed [3:0] w);
 always @(posedge clk) begin p <= 4'd2 ** a1; q <= 8'd2 ** a0;  r <= 5'd2 ** a2; s <= 4'd2 ** 5'd16; t <= 4'd2 ** 4'(a1); u <= 4'sd2 ** a2; v <= 2 ** a3; w <= 3'sd2 ** (a1 + a0);
 end
endmodule
