
module t6(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][15:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2);
  logic [1:0][15:0] x1;
  logic [1:0][15:0] x2;
  logic [1:0][15:0] x3;
  for (genvar i=0;i<2;i++) always_comb begin x1[i] = $signed(ib[i]) < 0 ? -ib[i] : ib[i]; if ((c > 4'd9)) x1[i] = (ib[i] & ib[i]) | (~ib[i] & ib[i]); else if ((c[0] & ~c[3])) x1[i] = x1[i] ^ ib[i]; end
  function automatic logic [4:0] lz2(input logic [15:0] x); logic [4:0] r; r = '0; for (int i=15;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<2;i++) begin : gx2 logic [4:0] n; assign n = lz2(ib[i]); always_comb begin x2[i] = ib[i] << n; x2[i][4:0] = x2[i][4:0] ^ n[4:0]; end end
  always_ff @(posedge clk) if (!rst_n) begin x3 <= '0; end else begin if (v) begin for (int i=0;i<2;i++) if (be[i]) x3[i] <= ib[i]; end end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
endmodule
