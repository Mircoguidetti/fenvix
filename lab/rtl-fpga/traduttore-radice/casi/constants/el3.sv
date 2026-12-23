module el3(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
localparam string N = "abc"; generate if (N == "abc") always @(posedge clk) q <= d; else always @(posedge clk) q <= ~d; endgenerate
endmodule
