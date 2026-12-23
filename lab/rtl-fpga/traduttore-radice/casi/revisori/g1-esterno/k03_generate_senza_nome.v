module q #(parameter P=1)(input clk, input we, input [3:0] a, output [3:0] o);
  generate if (P) begin
    reg [3:0] h = 2; always @(posedge clk) if (we) h <= a; assign o = h; end else assign o = 0;
  endgenerate
endmodule
