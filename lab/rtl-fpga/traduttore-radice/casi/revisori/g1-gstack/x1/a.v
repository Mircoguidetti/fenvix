module q(input clk, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] k; reg [3:0] c;
  always @(posedge clk) case (x[1:0]) 2'd0: k <= 4'd3; 2'd1: k <= x; 2'd2: k <= 4'd5; default: k <= 4'bxxxx; endcase
  always @* begin c = 4'bx; if (x[0]) c = 4'd7; if (x[3]) c = 4'd9; end
  assign o0 = k; assign o1 = c;
endmodule
