module t(input clk, input [3:0] a, input [1:0] i, output logic [3:0] hit, output logic one); localparam logic [3:0][3:0] P = {4'b1??0, 4'b01??, 4'b0000, 4'b111?};
 always_comb begin for (int k=0;k<4;k++) hit[k] = a ==? P[k]; one = a ==? P[i]; end endmodule
