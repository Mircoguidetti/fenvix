
module tz3(input clk, en, input [15:0] a, b, output logic [63:0] y, e); tri1 [3:0] w; bufif1 g(w[0],a[0],en); assign y=w; assign e={3'b111,en?a[0]:1'b1}; endmodule 
