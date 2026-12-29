
module t137(input logic clk, rst_n, v, input logic [3:0] c, input logic [2:0] be, input logic [2:0][3:0] ia, ib, output logic [11:0] o0, output logic [11:0] o1, output logic [11:0] o2, output logic [11:0] o3);
  logic [2:0][3:0] x1;
  logic [2:0][3:0] x2;
  logic [2:0][3:0] x3;
  logic [2:0][3:0] x4;
  always_ff @(posedge clk) if (!rst_n) begin x1 <= '0; end else begin if (v) begin for (int i=0;i<3;i++) if (be[i]) x1[i] <= ib[i]; end end
  function automatic logic [2:0] lz2(input logic [3:0] x); logic [2:0] r; r = '0; for (int i=3;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<3;i++) begin : gx2 logic [2:0] n; assign n = lz2(x1[i]); always_comb begin x2[i] = x1[i] << n; x2[i][2:0] = x2[i][2:0] ^ n[2:0]; end end
  function automatic logic [2:0] lz3(input logic [3:0] x); logic [2:0] r; r = 3'd4; for (int i=0;i<4;i++) if (x[i]) r = 3'(3-i); return r; endfunction
  for (genvar i=0;i<3;i++) begin : gx3 logic [2:0] n; assign n = lz3(ia[i]); always_comb begin x3[i] = ia[i] << n; x3[i][2:0] = x3[i][2:0] ^ n[2:0]; end end
  assign x4 = 12'({x1,x1} >> (x1[0][1:0] * 4));
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x4;
endmodule
