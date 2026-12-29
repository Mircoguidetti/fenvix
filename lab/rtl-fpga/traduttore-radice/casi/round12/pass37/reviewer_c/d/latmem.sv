module latmem #(parameter int D=8, W=16) (input logic clk, rst_n, input logic we, input logic [2:0] wa, ra, input logic [W-1:0] wd, output logic [W-1:0] rd); logic [W-1:0] m [D]; logic [D-1:0] g, gc; logic [W-1:0] wq;
 always_ff @(posedge clk) wq <= wd; always_ff @(negedge clk or negedge rst_n) if (!rst_n) g <= '0; else for (int i=0;i<D;i++) g[i] <= we && wa==i;
 assign gc = g & {D{clk}}; for (genvar i=0;i<D;i++) always_latch if (gc[i]) m[i] = wq; assign rd = m[ra]; endmodule
