module t(input clk, input [7:0] a, b, input rst, output logic [7:0] y, z, w);
 logic [7:0] m [3]; logic ck2; logic [7:0] lat [2];
 always_ff @(posedge clk or posedge rst) if (rst) ck2 <= 0; else ck2 <= ~ck2;
 always_ff @(posedge ck2 or posedge rst) if (rst) m <= '{default:8'h5}; else begin m[0] <= a; m[1] <= m[0]; m[2] <= m[1] + lat[0]; end
 always_latch if (!ck2) lat[0] = b; always_latch if (ck2) lat[1] = lat[0] ^ m[0];
 assign y = m[2]; assign z = lat[1]; always_ff @(negedge ck2) w <= m[1] ^ lat[1];
endmodule
