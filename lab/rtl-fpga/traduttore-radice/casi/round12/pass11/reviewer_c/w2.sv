module w2(input clk, input rst, input push, pop, input [3:0] n, input [7:0][7:0] di, output logic [7:0][7:0] dout, output logic [6:0] cnt);
  // byte FIFO shifted by a variable amount
  logic [63:0][7:0] q, x; logic [6:0] c;
  always_comb begin x = q; c = cnt; if (pop) begin for (int i = 0; i < 64; i++) x[i] = i + n < 64 ? q[i + n] : 8'h0; c = cnt > n ? cnt - n : 0; end
    if (push) for (int k = 0; k < 8; k++) if (c < 64) begin x[c[5:0]] = di[k]; c = c + 1; end end
  always_ff @(posedge clk) if (rst) begin q <= '0; cnt <= 0; end else begin q <= x; cnt <= c; end
  assign dout = q[7:0];
endmodule
