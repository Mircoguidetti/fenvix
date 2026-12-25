module t_k6(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] c = 0; always_ff @(posedge clk) c <= c + 1; always @(c) case (c) 1: y = a; 2: y = a + 1; default: y = y; endcase endmodule
