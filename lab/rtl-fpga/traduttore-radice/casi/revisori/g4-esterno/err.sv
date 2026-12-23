module q(input clk, input [3:0] d, output [3:0] o);
  reg [3:0] a; always @(posedge clk) begin a <= d; if (d == 4'hF) $error("no"); end
  assign o = a;
endmodule
