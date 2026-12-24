module v_carry(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
reg co; reg [7:0] s;
always @* {co, s} = d + g[7:0] + a;
always @(posedge clk) begin q <= {co, s}; p <= s; end
endmodule
