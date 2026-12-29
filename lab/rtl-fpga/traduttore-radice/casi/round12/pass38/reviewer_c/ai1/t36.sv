
module t36(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][7:0] ia, ib, output logic [15:0] o0, output logic [15:0] o1, output logic [15:0] o2, output logic [15:0] o3, output logic [15:0] o4);
  logic [1:0][7:0] x1;
  logic [1:0][7:0] x2;
  logic [1:0][7:0] x3;
  logic [1:0][7:0] x4;
  logic [15:0] m5 [4];
  logic [1:0] wa6;
  logic [1:0] ra7;
  logic [1:0][7:0] x8;
  always_comb for (int i=0;i<2;i++) begin unique case (c[1:0]) 2'd0: x1[i] = 8'(16'($signed(ia[i])) * 16'($signed(ib[i])) >>> 7); 2'd1: x1[i] = $signed(ia[i]) < 0 ? -ia[i] : ia[i]; 2'd2: x1[i] = ia[i] >> ib[i][2:0]; default: x1[i] = (ia[i] == ib[i]) ? '1 : ia[i] ^ ib[i]; endcase end
  for (genvar i=0;i<2;i++) begin : gx2 assign x2[i] = c[1] ? ^ib[i] ? ia[i] : ~ib[i] : (c[0] ? (ib[i] == ia[i]) ? '1 : ib[i] ^ ia[i] : 8'(ib[i] * ia[i])); end
  function automatic logic [3:0] lz3(input logic [7:0] x); logic [3:0] r; r = '0; for (int i=7;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<2;i++) begin : gx3 logic [3:0] n; assign n = lz3(ia[i]); always_comb begin x3[i] = ia[i] << n; x3[i][3:0] = x3[i][3:0] ^ n[3:0]; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x4 <= '0; end else begin if ((c > 4'd9)) begin x4 <= ib; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wa6 <= '0; ra7 <= '0; end else begin if (v) begin wa6 <= wa6 + 1'b1; end if ((c[0] & ~c[3])) begin ra7 <= ra7 + 1'b1; end end
  always_ff @(posedge clk) if (v) m5[wa6] <= x4 ^ x4;
  always_ff @(posedge clk) x8 <= m5[ra7];
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x4;
  assign o4 = x8;
endmodule
