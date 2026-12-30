module m1(input clk, en, input [7:0] a [64], w [64], input [5:0] r, c, output logic [15:0] y); // one condition, a function
 function automatic [15:0] mac(input [15:0] s, input [7:0] x, y); logic [16:0] t; t = s + x*y; return t[16] ? 16'hffff : t[15:0]; endfunction
 logic [15:0] s [64][64], n [64][64]; always_comb for (int i=0;i<64;i++) for (int j=0;j<64;j++) begin n[i][j] = s[i][j]; if (en) n[i][j] = mac(s[i][j], a[i], w[j]); end
 always_ff @(posedge clk) s <= n; assign y = s[r][c]; endmodule
module m2(input clk, en, input [7:0] a [64], w [64], input [5:0] r, c, output logic [15:0] y); // the same, written out
 logic [15:0] s [64][64], n [64][64]; always_comb for (int i=0;i<64;i++) for (int j=0;j<64;j++) begin n[i][j] = s[i][j]; if (en) n[i][j] = s[i][j] + a[i]*w[j]; end
 always_ff @(posedge clk) s <= n; assign y = s[r][c]; endmodule
module m3(input clk, en, input [7:0] a [64], w [64], input [5:0] r, c, output logic [15:0] y); // a local variable
 logic [15:0] s [64][64], n [64][64]; always_comb for (int i=0;i<64;i++) for (int j=0;j<64;j++) begin n[i][j] = s[i][j]; if (en) begin automatic logic [16:0] t = s[i][j] + a[i]*w[j]; n[i][j] = t[16] ? 16'hffff : t[15:0]; end end
 always_ff @(posedge clk) s <= n; assign y = s[r][c]; endmodule
module m4(input clk, input [63:0] en, input [7:0] a [64], w [64], input [5:0] r, c, output logic [15:0] y); // enables that change with the row, function without locals
 function automatic [15:0] mac(input [15:0] s, input [7:0] x, y); return s + x*y; endfunction
 logic [15:0] s [64][64], n [64][64]; always_comb for (int i=0;i<64;i++) for (int j=0;j<64;j++) begin n[i][j] = s[i][j]; if (en[i]) n[i][j] = mac(s[i][j], a[i], w[j]); end
 always_ff @(posedge clk) s <= n; assign y = s[r][c]; endmodule
module m5(input clk, en, input [4095:0][7:0] a, output logic [4095:0][7:0] y); // a wide relu lane, 4,096 numbers of 8 bits
 function automatic [7:0] relu(input signed [7:0] x); logic signed [8:0] t; t = x + 9'sd3; return t < 0 ? 8'd0 : t[7:0]; endfunction
 logic [4095:0][7:0] n; always_comb for (int i=0;i<4096;i++) begin n[i] = a[i]; if (a[i][0]) n[i] = relu(a[i]); end always_ff @(posedge clk) y <= n; endmodule
