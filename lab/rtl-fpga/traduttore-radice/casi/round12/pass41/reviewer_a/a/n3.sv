module f1(input logic [7:0] v, e, output logic [7:0] y); always_comb for (int i = 0; i < 8; i++) if (e[i] && i < 7) y[i] = |v[i +: 2]; else y[i] = v[i]; endmodule
module f2(input logic [7:0] v, output logic [7:0] y); for (genvar i = 0; i < 8; i++) assign y[i] = i == 7 ? v[7] : |v[i +: 2]; endmodule
module f3(input logic [7:0] v, output logic [7:0] y); always_comb for (int i = 0; i < 8; i++) begin y[i] = v[i]; if (i == 7) continue; y[i] = |v[i +: 2]; end endmodule
module f4(input logic [7:0] v, output logic [7:0] y); always_comb for (int i = 0; i < 8; i++) begin y[i] = v[i]; if (i == 7) break; y[i] = |v[i +: 2]; end endmodule
module f5(input logic [7:0] v, output logic [7:0] y); always_comb for (int i = 0; i < 8; i++) case (i) 7: y[i] = v[7]; default: y[i] = |v[i +: 2]; endcase endmodule
module f6(input logic [7:0] v, output logic [7:0] y); always_comb for (int i = 0; i < 8; i++) y[i] = |v[i +: 2]; endmodule
module f7(input logic clk, input logic [7:0] v, output logic [7:0] y); int j; always_ff @(posedge clk) begin j = 0; while (j < 8) begin y[j] <= j < 7 && |v[j +: 2]; j = j + 1; end end endmodule
module f8(input logic [7:0] v, output logic [7:0] y); function automatic logic g(input logic [7:0] x, input int i); return i > 6 ? x[7] : |x[i +: 2]; endfunction always_comb for (int i = 0; i < 8; i++) y[i] = g(v, i); endmodule
module f9(input logic [7:0] v, output logic [7:0] y); function automatic logic g(input logic [7:0] x, input int i); if (i > 6) return x[7]; return |x[i +: 2]; endfunction for (genvar i = 0; i < 8; i++) assign y[i] = g(v, i); endmodule
module f10 #(parameter N = 1)(input logic [N*4-1:0] v, input logic s, output logic [3:0] y); localparam B = N > 1 ? $clog2(N) : 1; logic [B-1:0] i; assign i = N > 1 ? s : 0; assign y = v[i*4 +: 4]; endmodule
module f11(input logic [1:0][3:0] v, input logic s, output logic [4:0] y); assign y = v[(s & 1'b0)*4 + 1][0 +: 4]; endmodule
module f12(input logic [15:0] v, output logic [7:0] y); logic [3:0] k; assign k = 4'd12; assign y = v[k +: 8] & 8'h0f; endmodule
module f13(input logic [15:0] v, input logic a, output logic [7:0] y); always_comb begin int k; k = 12; if (a) k = k - 4; if (a) y = v[k +: 8]; else y = v[k +: 4]; end endmodule
module f14(input logic [15:0] v, output logic [3:0] y); always_comb begin y = '0; for (int i = 0; i < 4; i++) begin int e; e = (i + 1) * 5; if (e > 16) e = 16; for (int j = i*5; j < e; j++) y[i] ^= v[j]; end end endmodule
module f15(input logic [15:0] v, output logic [3:0][4:0] y); for (genvar i = 0; i < 4; i++) if (i*5+5 <= 16) assign y[i] = v[i*5 +: 5]; else assign y[i] = 5'(v[15:i*5]); endmodule
module f16(input logic [15:0] v, output logic [3:0][4:0] y); always_comb for (int i = 0; i < 4; i++) y[i] = i*5+5 <= 16 ? v[i*5 +: 5] : {4'b0, v[15]}; endmodule
