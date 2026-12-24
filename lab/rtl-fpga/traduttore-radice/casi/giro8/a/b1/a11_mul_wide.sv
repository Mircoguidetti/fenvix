module a11_mul_wide(input clk, input signed [70:0] a, input signed [66:0] b, output reg signed [140:0] q, output reg [100:0] r);
always @(posedge clk) begin q <= a * b; r <= a * $unsigned(b); end
endmodule
