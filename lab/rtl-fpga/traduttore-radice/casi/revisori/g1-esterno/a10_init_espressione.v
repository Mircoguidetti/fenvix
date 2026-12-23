module q #(parameter P=5)(input clk, input we, input [7:0] a, output [7:0] o, output [7:0] p, output [7:0] r);
  reg [7:0] h = {4'd3, 4'd5}; reg [7:0] k = P+1; reg [7:0] j = -8'd3;
  always @(posedge clk) if (we) begin h <= a; k <= a+1; j <= a+2; end
  assign o = h; assign p = k; assign r = j;
endmodule
