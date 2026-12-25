module t_6(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] v = 9; reg [1:0] mode; initial mode = 2; always @* case (mode) 2: v = 3; default: v = 1; endcase assign y = v; endmodule
