// f15 latch, part read
module t(input clk, input [1:0] op, input [7:0] a, output logic [7:0] y); logic [7:0] s; always_latch if (clk) begin case (op) 0: s[3:0] = a; 1: s[3:0] = 2; 2: s[3:0] = 3; 3: s[3:0] = 4; endcase s[7:4] = s[3:0]; end assign y = s; endmodule
