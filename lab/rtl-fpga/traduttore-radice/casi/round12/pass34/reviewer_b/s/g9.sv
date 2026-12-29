module t(input logic clk, rst, input logic [7:0] idx, input logic [7:0] i0, input logic [63:0] i1, input logic signed [63:0] i2, input logic [63:0] i3, output logic signed [126:0] or0, output logic [95:0] or1, output logic [32:0] or2, output logic [7:0] or3);
logic signed [126:0] r0;
logic [95:0] r1;
logic [32:0] r2;
logic [7:0] r3;
logic signed [62:0] w0;
logic [30:0] w1;
logic signed [95:0] w2;
logic [30:0] w3;
logic [30:0] m [4]; logic signed [40:0] l;
function automatic logic [7:0] f0(input logic signed [95:0] x, input logic signed [31:0] y); logic [32:0] z; z = x ^ y; if (y[0]) z = z + 3; else if (x[0]) return x - y; for (int i=0;i<3;i++) z = {z, y[i]}; return z - y;  endfunction
function automatic logic signed [31:0] f1(input logic signed [0:0] x, input logic signed [31:0] y); logic [31:0] z; z = x ^ y; if (y[0]) z = z + 3; else if (x[0]) return x - y; for (int i=0;i<3;i++) z = {z, y[i]}; return z - y;  endfunction
function automatic logic signed [6:0] tb(input logic [2:0] x); case (x) 0: return 14; 1: return 44; 2: return -33; 3: return 33; 4: return 41; 5: return -9; 6: return -53; default: return -1; endcase endfunction
always_comb begin w0 = ((i1[50:2] * m[idx[1:0]]) << idx[1:0]); if ((9'sh1 - m[idx[1:0]])) w0 = f1((i2 - i2), (-i3)); else if (tb({i3})) w0[32] = (i1[idx[1:0] % 62 +: 2] - 33'she); end
assign w1 = 64'((-(~i1[52:47])));
always_comb begin w2 = tb({f1(i1, i0[idx[0:0] % 6 +: 2])}); if (5'(r2)) w2 = {(i3[62:0] >= r2), (70'sh6 ^ r2)}; else if ((w0 ? 33'h5 : w0)) w2[19] = tb({r2}); end
always_comb begin w3 = ((~w2) >>> idx[2:0]); if ((r1 > m[idx[1:0]])) w3 = ((r0[32:1] + i1) < (i0[idx[1:0] % 6 +: 2] >>> idx[1:0])); else if ((m[idx[1:0]] == i3)) w3[30] = f1(r0[110:105], i2); end
always_latch if (!clk && (i0 << idx[4:0])) l = ((!i3) == (i3 ? i1 : i0));
always_ff @(posedge clk) if ($signed({w3})) m[idx[3:2]] <= ((r0[49:3] >>> idx[2:0]) - (r1[idx[2:0] % 94 +: 2] / 8));
always_ff @(posedge clk or posedge rst) if (rst) r0 <= 0; else begin r0 <= (((-r2) ? (w1 | i0) : f1(r0, 4'hc)) - ((&{r1[idx[0:0] % 94 +: 2]}) * (w0 - r3))); if ((w3 + 9'h6)) r0[63:42] <= (w3 * i1); end
assign or0 = r0;
always_ff @(posedge clk) if (rst) r1 <= 3; else begin r1 <= (-((-r0[67:37]) - (w3 ? i1 : r0[89:32]))); if ((i3 | w1)) r1[48:32] <= (i1 & r3); end
assign or1 = r1;
always_ff @(posedge clk) if (rst) r2 <= 2; else begin r2 <= tb({((w2[idx[0:0] % 94 +: 2] % 3) > (-m[idx[1:0]]))}); if ((w2 << idx[7:0])) r2[16:11] <= (r2 + w2[idx[0:0] % 94 +: 2]); end
assign or2 = r2;
always_ff @(posedge clk or posedge rst) if (rst) r3 <= 2; else begin r3 <= f1(((w3 - w1) ^ (-i1)), (f0(w2, i3[idx[1:0] % 62 +: 2]) - (&{i0}))); if (40'(w1)) r3[4:2] <= (&{i3}); end
assign or3 = r3;
endmodule

