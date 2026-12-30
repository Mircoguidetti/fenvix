// 80 bit lanes of 10, a pointer that may point past the end, an accumulator, a comparison
module j2(input clk, rst_n, input [79:0] d, input [3:0] p, input signed [9:0] k, input en, output logic signed [15:0] acc, output logic [9:0] pick, output logic hit, output logic [2:0] c);
  assign pick = d[p * 10 +: 10]; assign hit = p < 8 && $signed(pick) > k;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc <= '0; c <= '0; end else if (en) begin if (p < 8) acc <= acc + 16'($signed(pick)); if (hit) c <= c + 1; end
endmodule
