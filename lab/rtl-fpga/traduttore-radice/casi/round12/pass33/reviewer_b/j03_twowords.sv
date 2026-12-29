module t(input clk, we, input [5:0] wa, a, b, input [15:0] d, output logic hi, output logic [15:0] m0);
  logic [15:0] m [64]; wire [16:0] s = m[a] + m[b]; always_ff @(posedge clk) begin if (we) m[wa] <= d; hi <= s < 17'd40001; m0 <= m[a]; end
endmodule
