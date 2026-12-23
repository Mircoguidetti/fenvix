`define L(d) `d
module q(input clka, input we, input [7:0] a, input [7:0] b, output [7:0] o0, output [7:0] o1);
  reg [3:0] sm [0:1];
  reg [3:0] zzzzz = 4'd0;
  always @(posedge clka) if (we) begin sm[0][3:2] <= a[3:2]; sm[1] <= a[7:4];
                                       sm[0][1:0] <= 2'd1; end
  always @(posedge clka) begin
`L(line) 6 "@SELF@" 0
                                       zzzzz[1:0] <= b[1:0];
`L(line) 10 "@SELF@" 0
    zzzzz[3:2] <= b[3:2];
  end
  assign o0 = {sm[1], sm[0]};
  assign o1 = {4'd0, zzzzz};
endmodule
