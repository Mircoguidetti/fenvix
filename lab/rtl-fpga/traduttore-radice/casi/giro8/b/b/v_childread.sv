module v_childread(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
reg [7:0] x; wire [7:0] w; v_childread_c u(.d(x), .y(w));
always @(posedge clk) begin x = d; q <= w; p <= x; end
endmodule
module v_childread_c(input [7:0] d, output [7:0] y); assign y = d + 1; endmodule
