module t(input logic clk, input logic [65:0] i0, input logic signed [32:0] i1, input logic [14:0] i2, input logic [14:0] i3, input logic [32:0] ar [8], input logic [3:0] ix, output logic [31:0] o0, output logic [4:0] o1, output logic [14:0] o2, output logic signed [14:0] o3, output logic [14:0] o4, output logic [127:0] o5, output logic [64:0] o6, output logic [46:0] o7, output logic [46:0] o8, output logic signed [129:0] o9);
 typedef struct packed {logic signed [6:0] a; logic [6:0] b; logic [1:0][14:0] c;} s_t; s_t st;
 function automatic logic signed [64:0] fn(input logic signed [64:0] a, input logic [64:0] b, input logic k); logic signed [64:0] t; t = k ? a - b : a >>> b[2:0]; if (t < 0) t = -t; fn = t ^ (b << 1); endfunction
 logic [0:0] r0;
 logic [95:0] r1;
 logic signed [7:0] r2;
 always_ff @(posedge clk) begin r0 <= ((i2 - 128'sh80000000000000000000000000000000) ? (i1 >> ix) : (2'h1 - ar[ix%8])); if ((ar[4] & r2)) r1 <= {{r1, r1}, (i1[29] ? r1[24+:70] : i0)}; r2 <= (128'sh1 != $countones(st)); st <= {2{(r0 ? r0 : ix[0+:4])}}; end
 assign o0 = -({{33'h0, r1[14+:44]}, (r2 + i1[19+:7])});
 assign o1 = ((33'(97'h1) >>> ar[ix%8]) - ({r1[8], ar[4]} > (r2 >> 37)));
 always_comb begin o2 = '0; for (int i=0;i<8;i++) if (ar[i] == st.b) o2 = o2 | ((i3[8] ^ st.a)); end
 always_comb begin o3 = '0; for (int i=0;i<8;i++) if (ar[i] != i3[12+:3]) o3 = o3 ^ ((i3 ^ 63'sh375943913ef00575)); end
 assign o4 = (^((r2 === 5'sh1f)) == ((i0[16+:40] ~^ 65'sh10000000000000000) ~^ (ar[ix%8] > i1[27+:2])));
 always_comb begin o5 = ((i0 === r0) & (16'hd3b3 >> ix)); if (($unsigned(st.c[ix[0]]) & (st ? st.c[ix[0]] : 128'h0))) o5 = ((st + st.a) != (r1 << 44)); end
 assign o6 = (r1[33+:27] + ((ar[ix%8] ? i2[5+:7] : i2) ~^ (st.c[ix[0]] ^ 96'sh56cfacc4eea9c58952395389)));
 assign o7 = ($signed($countones(st.c[ix[0]])) ~^ {i2, (r2 >> ix)});
 assign o8 = {2{ar[ix%8]}};
 always_comb begin o9 = (r1[5] < st.c[ix[0]]); if (((i3 === st.b) >>> ix)) o9 = {130'(i2[0+:14]), $signed(i0)}; end
endmodule
