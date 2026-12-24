module a12_shift_wide(input clk, input signed [99:0] a, input [7:0] n, input [69:0] m, output reg [99:0] q, output reg [99:0] r, output reg [99:0] s, output reg [99:0] t);
always @(posedge clk) begin q <= a >>> n; r <= a << n; s <= a >> n; t <= a << m; end
endmodule
