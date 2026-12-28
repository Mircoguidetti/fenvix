// f10 a register with blocking
module t(input clk, input [1:0] op, input [7:0] a, b, output logic [7:0] y); logic [7:0] s; always @(posedge clk) begin case (op) 0: s[3:0] = a; 1: s[3:0] = b; 2: s[3:0] = 3; 3: s[3:0] = 1; endcase s[7:4] = s[3:0] + s[7:4]; y <= s; end endmodule
