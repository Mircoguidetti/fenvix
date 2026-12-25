module gate(input clk, en, output g); reg l; always_latch if (!clk) l = en; assign g = clk & l; endmodule
module lane(input clk, en, input signed [15:0] a, b, output reg signed [31:0] acc); wire g; gate u(clk, en, g);
 always @(posedge g) acc <= acc + a * b; endmodule
module w3(input clk, input [3:0] en, input signed [15:0] a, b, output signed [33:0] t, output reg [31:0] mx);
 wire signed [31:0] r [0:3]; genvar i; generate for (i=0;i<4;i=i+1) begin : k lane l(clk, en[i], a >>> i, b - i, r[i]); end endgenerate
 assign t = r[0] + r[1] + r[2] + r[3]; integer j; always @* begin mx = r[0]; for (j=1;j<4;j=j+1) if (r[j] > $signed(mx)) mx = r[j]; end
endmodule
