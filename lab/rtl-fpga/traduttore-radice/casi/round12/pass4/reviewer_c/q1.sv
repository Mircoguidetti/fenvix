// the loop reads the register through a wire that is an unpacked array
module q1(input clk, input [2:0] n, input [7:0] d, output reg [7:0] c);
  integer i; wire [7:0] w [0:1];
  assign w[0] = c + 1; assign w[1] = c ^ d;
  always @(posedge clk) for (i=0; i<n; i=i+1) c <= w[i[0]];
endmodule
