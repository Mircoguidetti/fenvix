
module t7(input logic clk, rst_n, v, input logic [3:0] c, input logic [2:0] be, input logic [2:0][7:0] ia, ib, output logic [23:0] o0, output logic [23:0] o1, output logic [23:0] o2);
  logic [2:0][7:0] x1;
  logic [2:0][7:0] x2;
  logic [2:0][7:0] x3;
  function automatic logic [3:0] lz1(input logic [7:0] x); logic [3:0] r; r = 4'd8; for (int i=0;i<8;i++) if (x[i]) r = 4'(7-i); return r; endfunction
  for (genvar i=0;i<3;i++) begin : gx1 logic [3:0] n; assign n = lz1(ia[i]); always_comb begin x1[i] = ia[i] << n; x1[i][3:0] = x1[i][3:0] ^ n[3:0]; end end
  always_comb for (int i=0;i<3;i++) begin unique case (c[1:0]) 2'd0: x2[i] = ($signed(ib[i]) > $signed(ib[i])) ? ib[i] : ib[i]; 2'd1: x2[i] = 8'($signed(ib[i]) * $signed(ib[i])); 2'd2: x2[i] = ib[i] - ib[i]; default: x2[i] = $signed(ib[i]) < 0 ? -ib[i] : ib[i]; endcase end
  assign x3 = 24'({ib,x2} >> (x2[0][1:0] * 8));
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
endmodule
