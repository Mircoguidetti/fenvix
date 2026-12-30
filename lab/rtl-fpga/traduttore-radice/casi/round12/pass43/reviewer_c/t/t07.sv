module t07(input clk, input [3:0] a, output logic [15:0] y); logic [3:0] mem_q; wire [15:0] dec = 16'b1 << mem_q; always @(posedge clk) mem_q <= a; always @(dec) y = dec; endmodule
