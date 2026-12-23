// for generate senza begin/end
module al11(input clk, input a, output reg [3:0] q, output reg [3:0] c);
  reg [3:0] k; genvar i;
  for (i=0;i<4;i=i+1) always @(*) k[i] = 1'b1;
  always @(posedge clk) begin c <= c + 4'd1; q <= k ^ {4{a}}; end
endmodule
