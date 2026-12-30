module r6(input logic clk, input logic [1:0] s, input logic [127:0] d, input logic [15:0] k, output logic [127:0] q, output logic [31:0] w); // byte mask, transposition, indexed parts with structs
  typedef struct packed {logic [3:0][3:0][7:0] m;} mat; mat a, b; assign a = d; always_comb begin for (int i = 0; i < 4; i++) for (int j = 0; j < 4; j++) b.m[i][j] = k[4*i + j] ? a.m[j][i] : 8'h80; w = b.m[s]; w[8*s +: 8] = a.m[s][3 - s]; end
  always_ff @(posedge clk) q <= {b.m[2 +: 2], b.m[1:0]}; endmodule
