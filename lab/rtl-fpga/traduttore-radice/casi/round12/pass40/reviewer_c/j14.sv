// the tag is written into a latch file and in a memory with byte enables
module j14 (input logic clk, input logic [1:0] we, input logic [95:0] v, input logic [6:0] i, input logic [7:0] a, input logic [7:0] x, output logic [15:0] q);
  logic [7:0] b; logic s; logic [15:0] mem [256]; assign b = v[i +: 8]; assign s = i <= 7'd88 ? b[7] : 1'b1;
  always_ff @(posedge clk) begin for (int k=0;k<2;k++) if (we[k]) mem[a][8*k+:8] <= {x[6:0], s}; q <= mem[a]; end
endmodule
