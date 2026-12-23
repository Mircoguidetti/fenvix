module q(input clka, input we, input [3:0] a, input [7:0] b, output [7:0] o0, output [7:0] o1);
  reg [3:0] sm [0:1];
  reg [7:0] zz = 8'd0;
  always @(posedge clka) if (we) begin sm[0] <= a; sm[1] <= 4'd5; end
  always @(posedge clka) begin
    zz[3:0] <= b[3:0];
`line 4 "@SELF@" 0
                                       zz[7:4] <= b[7:4];
`line 9 "@SELF@" 0
  end
  assign o0 = {sm[1], sm[0]};
  assign o1 = zz;
endmodule
