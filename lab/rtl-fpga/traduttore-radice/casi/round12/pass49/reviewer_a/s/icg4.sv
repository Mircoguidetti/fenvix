//C clk=2@0,scan_clk=2@1
module t(input clk, scan_clk, scan, en, input [3:0] d, output logic [3:0] q);
  logic l; wire c = scan ? scan_clk : clk;
  always_latch if (!c) l = en | scan;
  always_ff @(posedge c) if (l) q <= d;
endmodule
