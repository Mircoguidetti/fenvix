module q(input clk, input [2:0] s, input [3:0] d, output [3:0] o, output [3:0] o2);
  reg [3:0] y, r;
  always @* (* parallel_case, full_case *) case (1'b1) s[0]: y = d; s[1]: y = ~d; s[2]: y = 4'd5; endcase
  always @(posedge clk) r <= y;
  assign o = y; assign o2 = r;
endmodule
