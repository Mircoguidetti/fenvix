// 128 lanes: each one writes one of 8 slots of its own piece of the word at its address; one process for each lane
module t(input clk, input [128-1:0] we, input [128-1:0][3:0] a, input [128-1:0][2:0] h, input [128-1:0][3:0] d, input [3:0] ra, output logic [128-1:0][7:0][3:0] q);
 logic [128-1:0][7:0][3:0] m [16]; for (genvar i = 0; i < 128; i++) begin : L always_ff @(posedge clk) if (we[i]) m[a[i]][i][h[i]] <= d[i]; end always_ff @(posedge clk) q <= m[ra]; endmodule
