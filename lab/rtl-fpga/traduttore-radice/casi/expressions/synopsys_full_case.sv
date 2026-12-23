module synopsys_full_case(input clk, input [2:0] s, input [3:0] a, input [3:0] b, output reg [3:0] o, output reg [3:0] o2);
  reg [3:0] t;
  always @* begin t = 4'd0; case (1'b1) // synopsys full_case parallel_case
   s[0]: t = a; s[1]: t = b; endcase end
  always @(posedge clk) o <= t;
  always @(posedge clk) case (1'b1) /* synthesis full_case */ s[0]: o2 <= a; s[2]: o2 <= b; endcase
endmodule
