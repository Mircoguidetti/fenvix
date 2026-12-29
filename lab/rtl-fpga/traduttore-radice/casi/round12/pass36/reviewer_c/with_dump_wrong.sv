module t(input logic clk, rst_n, input logic fill, clean, input logic [7:0] fa, ca, ra, output logic dq);
  logic [255:0] dirty;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) dirty <= '0; else begin if (clean) dirty[ca] <= 1'b0; if (fill) dirty[fa] <= 1'b1; end
  always_ff @(posedge clk) dq <= dirty[ra];
  initial begin $dumpfile("w.vcd"); $dumpvars(0, t); end
endmodule
