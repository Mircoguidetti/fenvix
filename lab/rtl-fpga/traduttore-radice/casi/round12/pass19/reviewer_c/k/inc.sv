module t(input clk, input signed [7:0] a, input [7:0] b, output reg [15:0] q);
always @(posedge clk) begin case (b) a**2: q <= 1; default: q <= b + a**3; endcase end
endmodule
