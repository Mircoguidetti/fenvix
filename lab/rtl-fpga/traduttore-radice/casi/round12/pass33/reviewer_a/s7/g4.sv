module s(input clk, input [3:0] e = 4'd5, output logic [3:0] q = 4'd2); always @(e) q = e + 1; endmodule
module t(input clk, input [3:0] a, output [3:0] y); logic [3:0] w; always_ff @(posedge clk) w <= a; s u(clk, w, y); endmodule
