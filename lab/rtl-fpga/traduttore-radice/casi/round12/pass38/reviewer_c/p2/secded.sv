module secded(input logic clk, we, input logic [4:0] wa, ra, input logic [63:0] d, input logic [71:0] flip, output logic [63:0] q, output logic ce, ue);
  function automatic logic [7:0] ecc(input logic [63:0] x); logic [7:0] c; logic [6:0] pos; c = 0; pos = 1; for (int i=0;i<64;i++) begin pos = pos + 1; while ((pos & (pos-1)) == 0) pos = pos + 1; for (int k=0;k<7;k++) if (pos[k]) c[k] ^= x[i]; end c[7] = ^x ^ ^c[6:0]; return c; endfunction
  logic [71:0] mem [32]; logic [71:0] r; logic [7:0] sy, ec; logic [63:0] fx;
  always_ff @(posedge clk) begin if (we) mem[wa] <= {ecc(d), d} ^ flip; r <= mem[ra]; end
  assign ec = ecc(r[63:0]); assign sy = ec ^ r[71:64];
  always_comb begin automatic logic [6:0] pos = 1; fx = r[63:0]; for (int i=0;i<64;i++) begin pos++; while ((pos & (pos-1)) == 0) pos++; if (sy[6:0] == pos) fx[i] = ~fx[i]; end end
  logic par; assign par = ^r; assign ce = par; assign ue = ~par & |sy[6:0]; assign q = ce ? fx : r[63:0];
endmodule
