module q(input clk, input rst, input a, b, output reg [7:0] o);
  wire [7:0] sr; reg ra, rb;
  always @(posedge clk) if (rst) begin ra <= 0; rb <= 0; end else begin ra <= a; rb <= b; end
  assign sr[7] = ra; assign sr[6] = rb; assign sr[5] = a; assign sr[4:2] = 3'h0; assign sr[1] = ra; assign sr[0] = b;
  always @(posedge clk) o <= sr;
endmodule
