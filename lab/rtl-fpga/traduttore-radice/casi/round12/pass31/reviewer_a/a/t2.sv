module m(input clk, output logic [3:0] q = 4'd9); endmodule
module n(input [3:0] a = 4'd7, input clk, output logic [3:0] y); logic [3:0] s = a; always_ff @(posedge clk) s <= s + a; assign y = s; endmodule
module t(input clk, output [3:0] y);
  wire [3:0] p; m u(.clk(clk), .q(p)); n v(.a(p), .clk(clk), .y(y));
endmodule
