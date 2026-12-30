// 16 lane simd alu with 512 bit registers, 32 of them, masks, shuffles by index, reduction
module t10 (input logic clk, rst, input logic [3:0] op, input logic [4:0] d, a, b, input logic [2:0] k, input logic v, input logic ld, input logic [511:0] m, output logic [511:0] o, output logic [15:0] mk);
  logic [15:0][31:0] vr [32]; logic [15:0] kr [8]; logic [15:0][31:0] x, y, z; logic [15:0] c; assign x = vr[a], y = vr[b];
  always_comb begin z = '0; c = '0; unique case (op) 0: for (int i = 0; i < 16; i++) z[i] = x[i] + y[i]; 1: for (int i = 0; i < 16; i++) z[i] = $signed(x[i]) * $signed(y[i]); 2: for (int i = 0; i < 16; i++) z[i] = $signed(x[i]) > $signed(y[i]) ? x[i] : y[i]; 3: for (int i = 0; i < 16; i++) z[i] = x[y[i][3:0]]; 4: for (int i = 0; i < 16; i++) z[y[i][3:0]] = x[i];
    5: begin for (int i = 0; i < 16; i++) z[0] += x[i]; end 6: for (int i = 0; i < 16; i++) c[i] = x[i] < y[i]; 7: begin automatic int n = 0; for (int i = 0; i < 16; i++) if (kr[k][i]) begin z[n[3:0]] = x[i]; n++; end end 8: for (int i = 0; i < 64; i++) z[i/4][8*(i%4) +: 8] = x[(63-i)/4][8*((63-i)%4) +: 8]; 9: z = x << {y[0][5:0], 3'b0}; 10: z = {16{x[y[0][3:0]]}}; default: z = x ^ y; endcase end
  always_ff @(posedge clk) begin if (rst) foreach (kr[i]) kr[i] <= '1; else if (v) begin if (op == 6) kr[d[2:0]] <= c & kr[k]; else for (int i = 0; i < 16; i++) if (kr[k][i] || op == 7) vr[d][i] <= z[i]; end if (ld) vr[d] <= m; end
  assign o = z, mk = kr[k];
endmodule
