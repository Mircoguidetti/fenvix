// M1: banco di registri fatto di latch (la forma del register file a latch di Ibex). Si ferma con "a loop of logic without a register".
module rf_latch(input clk, input rst_n, input [2:0] ra, input [2:0] wa, input we, input [7:0] wd, output [7:0] da);
  logic [7:0] mem [8]; logic [7:0] wq; logic [7:1] e, cl;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) wq <= '0; else if (we) wq <= wd;
  for (genvar i = 1; i < 8; i++) begin : g
    always_latch if (!clk) e[i] = we && wa == i;
    assign cl[i] = e[i] & clk;
    always_latch if (cl[i]) mem[i] = wq;
  end
  assign mem[0] = '0;
  assign da = mem[ra];
endmodule
