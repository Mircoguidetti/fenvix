module a1(input clk, input [3:0] i, j, input [7:0] d, output logic [15:0] v);
 always_ff @(posedge clk) if (i < 8) v[i] <= d[0];
 always_ff @(posedge clk) if (j >= 8) v[j] <= d[1];
endmodule
module a2(input clk, input [3:0] i, input [7:0] d, output logic [15:0] v);
 always_ff @(posedge clk) if (i < 7) v[i +: 2] <= d[1:0];
 always_ff @(posedge clk) if (i >= 8 && i != 15) v[i +: 2] <= d[3:2];
endmodule
module a3(input clk, input signed [4:0] i, input [7:0] d, output logic [15:0] v);
 always_ff @(posedge clk) if (i < 7 && i > -1) v[i +: 2] <= d[1:0];
 always_ff @(posedge clk) if (i >= 8) v[i] <= d[3];
endmodule
module a4(input clk, input signed [15:0] i, input [7:0] d, output logic [63:0] v);
 always_ff @(posedge clk) if (i < 16 && i >= 0) v[i] <= d[1];
 always_ff @(posedge clk) if (i >= 32 && i < 64) v[i] <= d[3];
endmodule
module a5(input clk, input signed [15:0] i, input [7:0] d, output logic [63:0] v);
 always_ff @(posedge clk) if (i < 16) v[i] <= d[1];
 always_ff @(posedge clk) if (i >= 32) v[i] <= d[3];
endmodule
module a6(input clk, input [15:0] i, input [7:0] d, output logic [63:0] v);
 always_ff @(posedge clk) begin if (i > 40) v[7:0] <= d; else v[i[4:0]] <= d[1]; end
 always_ff @(posedge clk) if (i >= 32 && i < 64) v[i] <= d[3];
endmodule
module a7(input clk, input [5:0] i, input [7:0] d, output logic [7:0] o, input [2:0] r);
 logic [7:0] m [8];
 always_ff @(posedge clk) if (i < 4) m[i] <= d;
 always_ff @(posedge clk) if (i >= 4 && i < 8) m[i] <= d + 1;
 assign o = m[r];
endmodule
module a8(input clk, input [5:0] i, input [7:0] d, output logic [7:0] o, input [2:0] r);
 logic [7:0] m [8];
 always_comb begin for (int k=0;k<4;k++) m[k] = k; if (i < 4) m[i][3:0] = d[3:0]; end
 always_comb begin for (int k=4;k<8;k++) m[k] = k; if (i >= 4 && i < 8) m[i][5:2] = d[3:0]; end
 assign o = m[r];
endmodule
module a9(input clk, input [5:0] i, input [7:0] d, output logic [31:0] v);
 always_comb begin v[15:0] = 0; if (i < 16) v[i] = d[0]; end
 always_comb begin v[31:16] = 0; case (i[4]) 1: if (!i[5]) v[i] = d[1]; default: ; endcase end
endmodule
module a10(input clk, input [7:0] i, input [7:0] d, output logic [35:0] v);
 always_ff @(posedge clk) begin automatic logic [7:0] k = i; if (k < 9) begin k = k * 2; v[k +: 2] <= d[1:0]; end end
 always_ff @(posedge clk) begin automatic logic [7:0] k = i; if (k >= 9 && k < 18) begin k = k << 1; v[k +: 2] <= d[1:0]; end end
endmodule
module a11(input clk, input [7:0] i, input [7:0] d, output logic [35:0] v);
 logic [7:0] n; always_ff @(posedge clk) n <= i;
 always_ff @(posedge clk) if (n < 18) v[n] <= d[0];
 always_ff @(posedge clk) if (n < 18) v[n + 18] <= d[1];
endmodule
module a12(input clk, input [7:0] i, input [7:0] d, output logic [35:0] v);
 logic [7:0] n; 
 always_ff @(posedge clk) begin n = i; if (n < 18) begin n = d; v[n[4:0]] <= d[0]; end end
endmodule
module a13(input clk, input [20:0] i, j, input [7:0] d, output logic [35:0] v);
 always_ff @(posedge clk) if (i < 18 || j < 3) v[i] <= d[0];
endmodule
module a14(input clk, input [20:0] i, j, input [7:0] d, output logic [35:0] v);
 always_ff @(posedge clk) if (!(i > 17)) v[i] <= d[0];
 always_ff @(posedge clk) if (!(i <= 17) && !(i >= 36)) v[i] <= d[1];
endmodule
