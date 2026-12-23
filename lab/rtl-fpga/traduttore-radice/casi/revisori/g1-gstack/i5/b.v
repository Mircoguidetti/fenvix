module q(input clk, input [3:0] x, output reg [3:0] o0, output [7:0] o1);
  localparam [7:0] S = "è"; assign o1 = S;
  always @(posedge clk) o0 <= x;
endmodule
