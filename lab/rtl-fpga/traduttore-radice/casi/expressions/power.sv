module power(input clk, input [3:0] a0, input [4:0] a1, input [7:0] a2, output reg [3:0] p, output reg [7:0] q, output reg [4:0] r, output reg [3:0] s);
 always @(posedge clk) begin p <= 4'd2 ** a1; q <= 8'd2 ** a0;  r <= 5'd2 ** a2; s <= 4'd2 ** a0;
 end
endmodule
