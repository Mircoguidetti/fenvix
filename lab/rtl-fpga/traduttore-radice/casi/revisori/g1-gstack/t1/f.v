module q(input clk, input rst, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] sm [0:1]; reg [1:0] l; reg [3:0] z = 4'd0;
  always @(posedge clk or posedge rst) if (rst) begin sm[0] <= 4'd5; sm[1] <= 4'd6; end else begin l <= x[1:0]; end
  always @(posedge clk) begin z <= x; end
  assign o0 = sm[0]; assign o1 = z ^ sm[1];
endmodule
