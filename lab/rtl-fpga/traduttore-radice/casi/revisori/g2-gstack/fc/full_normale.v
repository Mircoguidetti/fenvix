module q(input clk, input [2:0] s, input [3:0] a, input [3:0] b, output reg [3:0] o);
  reg [3:0] t;
  always @* begin t = 4'd0; (* full_case *) case (s[1:0]) 2'd1: t = a; 2'd2: t = b; endcase end
  always @(posedge clk) o <= t;
endmodule
