module x1(input clk, rst_n, input [3:0][15:0] a, b, input vld, input [4:0] sh, input rnd, output logic signed [15:0] y, output logic ov); // MAC, round, saturate
 logic signed [39:0] acc, s, r; always_comb begin s = acc; for (int i=0;i<4;i++) s += 40'($signed(a[i]) * $signed(b[i])); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) acc <= '0; else if (vld) acc <= s;
 always_comb begin r = rnd && sh != 0 ? acc + (40'sd1 <<< (sh-1)) : acc; r = r >>> sh; ov = r > 40'sd32767 || r < -40'sd32768; y = ov ? (r[39] ? 16'sh8000 : 16'sh7fff) : r[15:0]; end endmodule
