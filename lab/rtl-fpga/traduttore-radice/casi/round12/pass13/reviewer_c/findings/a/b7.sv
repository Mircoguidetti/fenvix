module b7(input clk, input [15:0] a,b, output logic [15:0] y, output logic [31:0] z, output logic [31:0] w);
  always_ff @(posedge clk) begin y <= (a*b)>>4; z <= a*b; w <= (a-b)*(a+b); end
endmodule
