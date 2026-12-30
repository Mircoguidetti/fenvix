module r1s #(parameter W=8, M=8)(input clk, input [W-1:0][M-1:0] a, input [5:0] s, output logic [M-1:0] y, z);
 logic [W-1:0][M-1:0] v; for (genvar i=W/2;i<W;i++) assign v[i] = a[i] ^ M'(i);
 always_comb begin for (int i=0;i<W/2;i++) v[i] = a[i]; y = v[0]; z = v[1]; v[1] = ~a[1]; end
endmodule
module r1w #(parameter W=66, M=64)(input clk, input [W-1:0][M-1:0] a, input [5:0] s, output logic [M-1:0] y, z);
 logic [W-1:0][M-1:0] v; for (genvar i=W/2;i<W;i++) assign v[i] = a[i] ^ M'(i);
 always_comb begin for (int i=0;i<W/2;i++) v[i] = a[i]; y = v[0]; z = v[1]; v[1] = ~a[1]; end
endmodule
module r2s #(parameter W=8, M=8)(input clk, input [W-1:0][M-1:0] a, input [5:0] s, output logic [M-1:0] y, z, output [M-1:0] t);
 logic [W-1:0][M-1:0] v; 
 always_comb begin for (int i=0;i<W;i++) begin v[i] = a[i]; if (i>0) v[i] = v[i] ^ v[i-1]; end y = v[0]; z = v[1]; v[1] = ~a[1]; end assign t = v[1]+v[W-1];
endmodule
module r2w #(parameter W=66, M=64)(input clk, input [W-1:0][M-1:0] a, input [5:0] s, output logic [M-1:0] y, z, output [M-1:0] t);
 logic [W-1:0][M-1:0] v; 
 always_comb begin for (int i=0;i<W;i++) begin v[i] = a[i]; if (i>0) v[i] = v[i] ^ v[i-1]; end y = v[0]; z = v[1]; v[1] = ~a[1]; end assign t = v[1]+v[W-1];
endmodule
module r3s #(parameter W=8, M=8)(input clk, en, input [W-1:0][M-1:0] a, input [5:0] s, output logic [M-1:0] y, z, output [M-1:0] t);
 logic [W-1:0][M-1:0] v; 
 always_ff @(posedge clk) begin for (int i=0;i<W;i++) begin if (en) v[i] = a[i]; if (i>0) v[i] = v[i] ^ v[i-1]; end y <= v[0]; z <= v[1]; v[1] = ~a[1]; end assign t = v[1]+v[W-1];
endmodule
module r3w #(parameter W=66, M=64)(input clk, en, input [W-1:0][M-1:0] a, input [5:0] s, output logic [M-1:0] y, z, output [M-1:0] t);
 logic [W-1:0][M-1:0] v; 
 always_ff @(posedge clk) begin for (int i=0;i<W;i++) begin if (en) v[i] = a[i]; if (i>0) v[i] = v[i] ^ v[i-1]; end y <= v[0]; z <= v[1]; v[1] = ~a[1]; end assign t = v[1]+v[W-1];
endmodule
module r4s #(parameter W=8, M=8)(input clk, en, rst, input [W-1:0][M-1:0] a, input [5:0] s, output logic [M-1:0] y, z, output [M-1:0] t);
 logic [W-1:0][M-1:0] v; 
 always_ff @(posedge clk or posedge rst) if (rst) v <= '0; else begin for (int i=0;i<W;i++) begin if (en) v[i] <= v[i] + a[i]; if (a[i][0]) v[i][0] <= v[(i+1)%W][1]; end end assign t = v[1]+v[W-1]; assign y=v[s]; assign z=v[2];
endmodule
module r4w #(parameter W=66, M=64)(input clk, en, rst, input [W-1:0][M-1:0] a, input [5:0] s, output logic [M-1:0] y, z, output [M-1:0] t);
 logic [W-1:0][M-1:0] v; 
 always_ff @(posedge clk or posedge rst) if (rst) v <= '0; else begin for (int i=0;i<W;i++) begin if (en) v[i] <= v[i] + a[i]; if (a[i][0]) v[i][0] <= v[(i+1)%W][1]; end end assign t = v[1]+v[W-1]; assign y=v[s]; assign z=v[2];
endmodule
module r5s #(parameter W=8, M=8)(input clk, en, input [W-1:0][M-1:0] a, input [5:0] s, output logic [M-1:0] y, z, output [M-1:0] t);
 logic [W-1:0][M-1:0] v; 
 always_latch begin for (int i=0;i<W;i++) if (en) v[i] = a[i]; else if (a[i][0]) v[i][0] = a[i][1]; end assign t = v[1]+v[W-1]; assign y=v[s]; assign z=v[2];
endmodule
module r5w #(parameter W=66, M=64)(input clk, en, input [W-1:0][M-1:0] a, input [5:0] s, output logic [M-1:0] y, z, output [M-1:0] t);
 logic [W-1:0][M-1:0] v; 
 always_latch begin for (int i=0;i<W;i++) if (en) v[i] = a[i]; else if (a[i][0]) v[i][0] = a[i][1]; end assign t = v[1]+v[W-1]; assign y=v[s]; assign z=v[2];
endmodule
module r6s #(parameter W=8, M=8)(input clk, en, input [W-1:0][M-1:0] a, input [5:0] s, output logic [M-1:0] y, z, output [M-1:0] t);
 logic [W-1:0][M-1:0] v, w; 
 always_ff @(posedge clk) begin for (int i=0;i<W;i++) begin v[i] <= a[i]; if (v[i][0]) continue; if (a[i]==3) break; v[i] <= v[i] + 1; w[i] = v[i]; if (en) w[i][1:0] = w[i][3:2]; y <= w[i]; end z <= w[1]; end assign t = v[1]+w[W-1];
endmodule
module r6w #(parameter W=66, M=64)(input clk, en, input [W-1:0][M-1:0] a, input [5:0] s, output logic [M-1:0] y, z, output [M-1:0] t);
 logic [W-1:0][M-1:0] v, w; 
 always_ff @(posedge clk) begin for (int i=0;i<W;i++) begin v[i] <= a[i]; if (v[i][0]) continue; if (a[i]==3) break; v[i] <= v[i] + 1; w[i] = v[i]; if (en) w[i][1:0] = w[i][3:2]; y <= w[i]; end z <= w[1]; end assign t = v[1]+w[W-1];
endmodule
module r7s #(parameter W=8, M=8)(input clk, en, input [W-1:0][M-1:0] a, input [5:0] s, output logic [M-1:0] y, z, output [M-1:0] t);
 logic [W-1:0][M-1:0] v; 
 always_comb begin for (int i=0;i<W;i++) begin v[i] = a[i]; if (en) v[i][M-1:1] = v[i][M-2:0]; end z = v[s]; for (int i=0;i<W;i++) v[i] = v[W-1-i]; y = v[s]; end assign t = v[1]+v[W-1];
endmodule
module r7w #(parameter W=66, M=64)(input clk, en, input [W-1:0][M-1:0] a, input [5:0] s, output logic [M-1:0] y, z, output [M-1:0] t);
 logic [W-1:0][M-1:0] v; 
 always_comb begin for (int i=0;i<W;i++) begin v[i] = a[i]; if (en) v[i][M-1:1] = v[i][M-2:0]; end z = v[s]; for (int i=0;i<W;i++) v[i] = v[W-1-i]; y = v[s]; end assign t = v[1]+v[W-1];
endmodule
module r8s #(parameter W=8, M=8)(input clk, en, input [W-1:0][M-1:0] a, input [5:0] s, output logic [M-1:0] y, z, output [M-1:0] t);
 logic [W-1:0][M-1:0] v; 
 always_comb begin y = 0; for (int i=0;i<W;i++) begin if (a[i][0]) v[i] = a[i]; else v[i][M-1:1] = a[i][M-1:1]; if (!a[i][0]) v[i][0] = en; y ^= v[i]; end z = v[s]; end assign t = v[1]+v[W-1];
endmodule
module r8w #(parameter W=66, M=64)(input clk, en, input [W-1:0][M-1:0] a, input [5:0] s, output logic [M-1:0] y, z, output [M-1:0] t);
 logic [W-1:0][M-1:0] v; 
 always_comb begin y = 0; for (int i=0;i<W;i++) begin if (a[i][0]) v[i] = a[i]; else v[i][M-1:1] = a[i][M-1:1]; if (!a[i][0]) v[i][0] = en; y ^= v[i]; end z = v[s]; end assign t = v[1]+v[W-1];
endmodule
module r9s #(parameter W=8, M=8)(input clk, en, input [W-1:0][M-1:0] a, input [5:0] s, output logic [M-1:0] y, z, output [M-1:0] t);
 logic [W-1:0][M-1:0] v; 
 always_ff @(posedge clk) begin for (int i=0;i<W;i++) begin v[i] = v[i] + 1; if (en) v[i] = a[i]; end y <= v[0]; z <= v[1]; v = {v[W-2:0], a[0]}; for (int i=0;i<W;i+=2) v[i][0] = ~v[i][0]; end assign t = v[1]+v[W-1];
endmodule
module r9w #(parameter W=66, M=64)(input clk, en, input [W-1:0][M-1:0] a, input [5:0] s, output logic [M-1:0] y, z, output [M-1:0] t);
 logic [W-1:0][M-1:0] v; 
 always_ff @(posedge clk) begin for (int i=0;i<W;i++) begin v[i] = v[i] + 1; if (en) v[i] = a[i]; end y <= v[0]; z <= v[1]; v = {v[W-2:0], a[0]}; for (int i=0;i<W;i+=2) v[i][0] = ~v[i][0]; end assign t = v[1]+v[W-1];
endmodule
