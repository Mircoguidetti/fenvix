module q(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  reg [3:0] __Vsm [0:1];
  always @(posedge clka) if (we) begin __Vsm[0] <= 4'd5; __Vsm[1] <= a[3:0]; end
  assign o0 = {__Vsm[1], __Vsm[0]};
  assign o1 = 8'd0;
endmodule
