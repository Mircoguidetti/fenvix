module n(input [3:0] a = 4'd7, input clk, output logic [3:0] y, output logic [3:0] rom [2]); localparam int K = 3; logic [3:0] s; 
  logic [3:0] tb [2] = '{a, a + 1}; assign rom = tb;
  always_ff @(posedge clk) s <= tb[s[0]]; assign y = s; endmodule
module t(input clk, output [3:0] y, z);
  logic [3:0] r0 [2], r1 [2]; n v(.a(4'd1), .clk(clk), .y(y), .rom(r0)); n w(.clk(clk), .y(z), .rom(r1));
endmodule
