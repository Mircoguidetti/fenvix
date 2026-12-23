module q(input clk, input [1:0] s, input [3:0] a, input [3:0] b, output reg [3:0] o);
  reg [3:0] r = 4'd6;
  always_ff @(posedge clk) unique case (s) 2'd0: r <= a; 2'd1: r <= b; endcase
  assign o = r;
endmodule
