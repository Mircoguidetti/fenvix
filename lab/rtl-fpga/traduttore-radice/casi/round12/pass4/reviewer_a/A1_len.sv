// checksum of the first `len` bytes of a buffer, and the mask of its valid bytes
module sum8(input clk, input start, input [7:0] len, input we, input [7:0] wa, wd, output logic [15:0] sum); logic [7:0] m [0:255];
  always_ff @(posedge clk) if (we) m[wa] <= wd;
  always_ff @(posedge clk) if (start) begin automatic logic [15:0] t = 0; for (int i = 0; i < len; i++) t = t + m[i[7:0]]; sum <= t; end endmodule
module mask8(input clk, input [7:0] len, output logic [255:0] keep); always_ff @(posedge clk) begin keep <= '0; for (int i = 0; i < len; i++) keep[i] <= 1'b1; end endmodule
module mask9(input clk, input [8:0] len, output logic [511:0] keep); always_ff @(posedge clk) begin keep <= '0; for (int i = 0; i < len; i++) keep[i] <= 1'b1; end endmodule
module mask10(input clk, input [9:0] len, output logic [1023:0] keep); always_ff @(posedge clk) begin keep <= '0; for (int i = 0; i < len; i++) keep[i] <= 1'b1; end endmodule
