module foreach_generate(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  genvar g; wire [7:0] w; for (g = 0; g < 8; g++) begin : l if (g % 2) assign w[g] = d[g]; else assign w[g] = ~d[g]; end always @(posedge clk) q <= w;
endmodule

