`define SZ 3
// register file with live value table: N write ports, M read ports, bypass by loops, 64 words of 256 bits
module t02 #(parameter int NW = `ifdef SZ `SZ `else 2 `endif, NR = 2 * NW, D = 64, W = 256) (input logic clk, input logic [NW-1:0] we, input logic [NW-1:0][5:0] wa, input logic [NW-1:0][W-1:0] wd, input logic [NR-1:0][5:0] ra, output logic [NR-1:0][W-1:0] rd);
  logic [$clog2(NW)-1:0] lvt [D];
  always_ff @(posedge clk) for (int w = 0; w < NW; w++) if (we[w]) lvt[wa[w]] <= $clog2(NW)'(w);
  for (genvar r = 0; r < NR; r++) begin : gr
    logic [NW-1:0][W-1:0] q; logic [$clog2(NW)-1:0] s; logic [W-1:0] by; logic bv;
    for (genvar w = 0; w < NW; w++) begin : gw logic [W-1:0] m [D]; always_ff @(posedge clk) begin if (we[w]) m[wa[w]] <= wd[w]; q[w] <= m[ra[r]]; end end
    always_ff @(posedge clk) begin s <= lvt[ra[r]]; bv <= 0; for (int w = 0; w < NW; w++) if (we[w] && wa[w] == ra[r]) begin bv <= 1; by <= wd[w]; end end
    assign rd[r] = bv ? by : q[s];
  end
endmodule
