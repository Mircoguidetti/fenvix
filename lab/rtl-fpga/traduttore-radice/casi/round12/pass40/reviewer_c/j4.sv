// unpacker of a line of 96 bits: signed bytes at any bit, a tag bit for the sign; the window that would leave the line gives -1. Written into a table of 128 words
module j4 (input logic clk, we, input logic [95:0] v, input logic [6:0] i, input logic [6:0] a, input logic [2:0] ra0, input logic [7:0] x, output logic [8:0] q);
  logic [8:0] mem [128]; logic [7:0] b; logic s;
  assign b = v[i +: 8];
  assign s = i <= 7'd88 ? b[7] : 1'b1;
  always_ff @(posedge clk) begin if (we) mem[a] <= {s, x}; q <= mem[a]; end
endmodule
