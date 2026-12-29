module t(input logic clk, input logic [3:0] we, input logic [11:0] a, input logic [31:0] d, output logic [31:0] q);
 logic [31:0] m [0:4095]; always_ff @(posedge clk) begin for (int i=0;i<4;i++) if (we[i]) m[a][i*8+:8] <= d[i*8+:8]; q <= m[a]; end
endmodule
