// latch based register file, two phase, with write pulses gated by the clock; read through generate or-mux
module w02 #(parameter int D = 16, W = 24) (input logic clk, we, input logic [3:0] wa, ra, input logic [W-1:0] wd, output logic [W-1:0] rd, rq); logic [W-1:0] m [D], wl; logic [D-1:0] ge, g; logic [3:0] wal; logic wel;
  always_latch if (clk == 0) begin wl = wd; end always_ff @(posedge clk) begin wal <= wa; wel <= we; rq <= rd; end
  always_comb for (int i = 0; i < D; i++) ge[i] = we && wa == 4'(i); logic [D-1:0] gl; always_latch if (!clk) gl = ge; assign g = gl & {D{clk}};
  for (genvar i = 0; i < D; i++) begin : w always_latch if (g[i]) m[i] = wl; end
  assign rd = m[ra];
endmodule
