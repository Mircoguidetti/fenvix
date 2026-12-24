module v_hierread(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
v_hierread_c u(.clk(clk), .d(d));
always @(posedge clk) begin q <= u.r + u.w; p <= 0; end
endmodule
module v_hierread_c(input clk, input [7:0] d); reg [7:0] r; wire [3:0] w = r[5:2]; always @(posedge clk) r <= d; endmodule
