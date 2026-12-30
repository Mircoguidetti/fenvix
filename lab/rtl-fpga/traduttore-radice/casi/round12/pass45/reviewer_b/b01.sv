module b01(input clk, input rst_n, input [2:0] s, input [1:0] ba, input [7:0] d [4], input we, output logic [7:0] q [4], output logic [31:0] acc);
 // rows kept by array, function with array args & ref-like task
 logic [255:0] row [4], nx [4]; logic [1:0] p;
 task automatic put(input int k, input logic [7:0] v); nx[k[1:0]][s*8 +: 8] = v; nx[k[1:0]][255 -: 8] ^= v; endtask
 always_comb begin nx = row; p = ba; for (int i = 0; i < 4; i++) begin if (we) put(i, d[i] + nx[(i+3)%4][s*8 +: 8]); if (nx[i][255]) begin nx[i][127:64] = nx[i][63:0]; if (nx[i][70 +: 4] == 3) continue; nx[p][200 +: 8] = nx[i][64 +: 8]; p++; end end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) row <= '{default: '0}; else row <= nx;
 always_comb for (int i = 0; i < 4; i++) q[i] = row[i][s*8 +: 8] ^ row[i][207:200]; always_ff @(posedge clk) acc <= row[ba][95:64];
endmodule
