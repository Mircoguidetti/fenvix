module p_cam(input clk, rst, input we, re, input [7:0] wa, input [31:0] key, d, output logic hit, output logic [31:0] q, output logic [7:0] idx, output logic [255:0] vld);
 logic [31:0] tag [256], dat [256]; logic [7:0] age [256];
 always_ff @(posedge clk) if (rst) begin vld <= 0; for (int i = 0; i < 256; i++) age[i] <= 0; end else begin if (we) begin tag[wa] <= key; dat[wa] <= d; vld[wa] <= 1; age[wa] <= 0; end
  for (int i = 0; i < 256; i++) if (re && vld[i] && tag[i] != key && age[i] != 8'hff && !(we && wa == i)) age[i] <= age[i] + 1; end
 always_comb begin hit = 0; q = 0; idx = 0; for (int i = 255; i >= 0; i--) if (vld[i] && tag[i] == key) begin hit = 1; q = dat[i]; idx = 8'(i); end end
endmodule
