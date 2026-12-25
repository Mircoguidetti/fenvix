module wb_condition(input clk, input [7:0] s, output logic [7:0] y); logic [7:0] x = 0; wire full = x[3:0] == 4'hf; always @(posedge clk) begin if (full) y <= s; x = x + 1; end endmodule
