// f12 enum full
module t(input clk, input [1:0] op, input [7:0] a, output logic [7:0] y); typedef enum logic [1:0] {A, B, C, D} e; e x; assign x = e'(op); logic [7:0] s; always_comb begin unique case (x) A: s[3:0] = a; B: s[3:0] = 2; C: s[3:0] = 3; D: s[3:0] = 4; endcase s[7:4] = ~s[3:0]; y = s; end endmodule
