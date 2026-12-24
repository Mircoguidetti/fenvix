module i8(input clk, input rst, input push, input pop, input [7:0] d, output logic [7:0] q, output logic full);
  logic [7:0] mem [0:3]; logic [2:0] cnt;
  // shift fifo
  always_ff @(posedge clk) if (rst) cnt <= 0; else begin
    if (pop && cnt != 0) for (int i = 0; i < 3; i++) mem[i] <= mem[i+1];
    if (push && !full) mem[cnt - (pop && cnt != 0)] <= d;
    cnt <= cnt + (push && !full) - (pop && cnt != 0);
  end
  assign full = cnt == 4, q = mem[0];
endmodule
