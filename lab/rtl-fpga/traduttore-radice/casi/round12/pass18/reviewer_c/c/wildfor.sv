module t(input clk, input [3:0] a, output logic [3:0] hit); localparam logic [3:0] P [4] = '{4'b1??0, 4'b01??, 4'b0000, 4'b111?};
 always_comb begin for (int i=0;i<4;i++) hit[i] = a ==? P[i]; end endmodule
