// f2 full case on part, other bits by another process
module t(input clk, input [1:0] op, input [7:0] a, b, output logic [7:0] y); logic [7:0] s; assign s[7:4] = b[7:4]; always_comb begin case (op) 0: s[3:0] = a[3:0]; 1: s[3:0] = b[3:0]; 2: s[3:0] = a[7:4]; 3: s[3:0] = 4'd9; endcase y = {s[5:2], s[3:0]}; end endmodule
