module uif(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
 always @(posedge clk) begin unique if (a) q <= d; else if (b) q <= e; else q <= 1; unique case (1'b1) a: p <= 1; b: p <= 2; default: p <= 3; endcase end
endmodule
