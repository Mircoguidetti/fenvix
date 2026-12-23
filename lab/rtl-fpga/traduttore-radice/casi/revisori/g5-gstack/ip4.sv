module q(input clk, input [3:0] d, output [7:0] o, output [3:0] c);
  reg [7:0] a = 8'h11; reg [3:0] k = 2; initial begin k = 4'd5; a = {k, 4'd1}; end
  always @(posedge clk) begin a <= {d,d}; if (d[0]) k <= d; end
  assign o = a; assign c = k;
endmodule
