module c3(input clk, input [3:0] d, input s, output logic [3:0] total, output logic [3:0] o);
  logic [3:0] w;
  always_comb begin w = 0; if (s) w = total + 4'd1; end
  always @(posedge clk) begin total[1:0] = d[1:0]; total[3:2] <= d[3:2]; o <= w; end
endmodule
