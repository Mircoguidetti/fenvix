module mem_part_loop(input clk, input [1:0] a, input [3:0] we, input [31:0] d, output logic [31:0] o);
  logic [31:0] m [0:3];
  always_ff @(posedge clk) begin for (int k = 0; k < 4; k++) if (we[k]) m[a][8*k +: 8] <= d[8*k +: 8]; o <= m[a]; end
endmodule
