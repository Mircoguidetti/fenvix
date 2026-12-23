module q(input clk, input [3:0] d, input [1:0] s, output logic [3:0] o, output [3:0] o2);
  reg [3:0] a;
  always_comb begin o = 4'd9; unique case (s) 2'd0: o = d; 2'd1: o = ~d; endcase end
  always @(posedge clk) a <= d;
  assign o2 = a;
endmodule
