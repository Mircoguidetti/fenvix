module t(input clk, input [7:0] d, input [1:0] a, output logic [7:0] q); wire [7:0] w[4]; for (genvar i=0;i<4;i++) assign w[i]=d+i; always_ff @(posedge clk) q <= w[a]; endmodule
