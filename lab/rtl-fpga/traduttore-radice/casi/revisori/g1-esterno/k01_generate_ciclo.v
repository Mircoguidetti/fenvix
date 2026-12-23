module q(input clk, input we, input [3:0] a, output [3:0] o);
  wire [3:0] c [0:2]; assign c[0] = a;
  genvar i; generate for (i=0;i<2;i=i+1) begin : g
    reg [3:0] h = i; always @(posedge clk) if (we) h <= c[i] ^ 4'd3; assign c[i+1] = h; end
  endgenerate
  assign o = c[2];
endmodule
