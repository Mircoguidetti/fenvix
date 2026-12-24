module sp #(parameter string NAME = "abc") (input logic clk, input logic [7:0] d, output logic [7:0] q);
  initial q = 8'd0;
  always @(posedge clk) q <= d;
endmodule
