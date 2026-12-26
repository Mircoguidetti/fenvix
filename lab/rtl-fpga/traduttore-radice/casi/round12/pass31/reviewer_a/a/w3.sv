module t(input clk, rst, input [3:0] key, input [63:0] d, input ld, output logic [63:0] q, output logic [6:0] cnt, output logic par, output logic [5:0] fs, output logic any);
  typedef logic [3:0][3:0][3:0] st_t; st_t s, n;
  function automatic logic [3:0] sb(input logic [3:0] x); unique case (x) 0: return 12; 1: return 5; 2: return 6; 3: return 11; 4: return 9; 5: return 0; 6: return 10; 7: return 13; 8: return 3; 9: return 14; 10: return 15; 11: return 8; 12: return 4; 13: return 7; 14: return 1; 15: return 2; endcase endfunction
  always_comb begin foreach (n[i, j]) n[i][j] = sb(s[(i + 1) % 4][3 - j]) ^ (i == j ? key : 4'(i * j)); end
  always_ff @(posedge clk) if (rst) begin s <= '0; cnt <= 0; end else if (ld) begin s <= d; cnt <= 0; end else begin s <= {<<4{n}}; cnt += 1; end
  assign q = s; assign par = ^{s, cnt}; always_comb begin any = 0; fs = 0; for (int i = 63; i >= 0; i--) if (q[i]) begin fs = i; any = 1; end end
endmodule
