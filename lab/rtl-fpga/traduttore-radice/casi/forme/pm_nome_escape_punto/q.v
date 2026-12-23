module q(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  reg [3:0] \g.k ;
  always @(posedge clka) if (we) \g.k  <= 4'd6;
  if (1) begin : g
    reg [3:0] k = 4'd0;
    always @(posedge clka) k <= a[3:0];
  end
  assign o0 = {g.k, \g.k };
  assign o1 = a;
endmodule
