module cc #(parameter P = 3)(input clk, input [7:0] x, output reg [15:0] y); localparam int Q = P + 2; genvar i; generate for (i=0;i<Q;i=i+1) begin:g always @(posedge clk) y[i] <= x[i]; end endgenerate endmodule 
module i_ovr1_lpg(input clk, input a, input rst, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, output logic [15:0] q);
 wire [15:0] y; cc #(.P('1)) u(clk, d, y); always @(posedge clk) q <= y;
endmodule
