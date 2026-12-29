// key value cache of a transformer: 256 entries of quantised values, unpacked from a bus of 128 bits at any nibble; past the line it is filled with the zero point
module r1 (input logic clk, rst_n, input logic we, input logic [127:0] line, input logic [4:0] nib, input logic [7:0] wa, ra, input logic [3:0] zp, output logic [15:0] rd);
  logic [15:0] kv [256]; logic [15:0] w; logic [6:0] sh; assign sh = {nib, 2'b0};
  always_comb for (int i = 0; i < 4; i++) w[4*i +: 4] = (nib + 5'(i) < 5'd32 - 5'(i)) ? line[sh + 7'(4*i) +: 4] : zp;
  always_ff @(posedge clk) begin if (we) kv[wa] <= w; rd <= kv[ra]; end
endmodule
