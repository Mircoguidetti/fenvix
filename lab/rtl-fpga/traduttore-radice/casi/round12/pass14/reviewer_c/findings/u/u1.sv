module u1(input clk, c, input [7:0] a, b, output [7:0] o); always_ff @(posedge clk) begin end wire [7:0] w; for (genvar i=0;i<8;i++) begin assign w[7-i] = a[i]; end assign o = w; endmodule
