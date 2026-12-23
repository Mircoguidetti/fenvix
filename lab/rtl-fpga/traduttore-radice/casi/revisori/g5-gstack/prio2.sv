module q(input clk, input [3:0] d, input [1:0] s, output [3:0] o);
  reg [3:0] a;
  always @(posedge clk) priority case (s) 2'd0: a <= d; 2'd1: a <= ~d; endcase
  assign o = a;
endmodule
