// clock tree: 128 rows with a gate for each one behind 8 gates of a region, scan enable, registers with async reset, a memory on a gated clock
module icg(input logic clk, en, te, output logic q); logic l; always_latch if (!clk) l = en | te; assign q = l & clk; endmodule
module x01w #(parameter G = 2, R = 4) (input logic clk, rst_n, te, input logic [G-1:0] ge, input logic [G*R-1:0] re, input logic [15:0] d, input logic [$clog2(G*R)-1:0] s, output logic [15:0] q, output logic [31:0] cnt);
  logic [G-1:0] gc; logic [15:0] r [G*R]; logic [15:0] m [G][32];
  for (genvar g = 0; g < G; g++) begin : gg icg u (.clk, .en(ge[g]), .te, .q(gc[g])); always_ff @(posedge gc[g]) if (re[g]) m[g][s[4:0]] <= d;
    for (genvar i = 0; i < R; i++) begin : gr logic c; icg v (.clk(gc[g]), .en(re[g*R+i]), .te, .q(c)); always_ff @(posedge c or negedge rst_n) if (!rst_n) r[g*R+i] <= '0; else r[g*R+i] <= r[g*R+i] + d; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q <= '0; cnt <= '0; end else begin q <= r[s] ^ m[s[$clog2(G)-1:0]][s[4:0]]; cnt <= cnt + 32'($countones(gc)); end
endmodule
