module t(input clk, input x, input [3:0] d, output logic [3:0] y, z); task tk(input [3:0] a); logic [3:0] c = 0; c = c + a; y <= c; endtask always @(posedge clk) tk(d); assign z = 0; endmodule
