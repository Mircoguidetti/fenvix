module t(input clk, input rst_n, input [63:0] a, input [31:0] s, input [7:0] d, output logic [7:0] o);logic [255:0] q0; always_ff @(posedge clk) begin q0[s[4:0]*8+:8]<=q0[7:0]+d; q0[255:248]<=q0[15:8]; end
 logic [255:0] q1; always_ff @(posedge clk) begin q1[s[4:0]*8+:8]<=q1[7:0]+d; q1[255:248]<=q1[15:8]; end
 logic [255:0] q2; always_ff @(posedge clk) begin q2[s[4:0]*8+:8]<=q2[7:0]+d; q2[255:248]<=q2[15:8]; end
 logic [255:0] q3; always_ff @(posedge clk) begin q3[s[4:0]*8+:8]<=q3[7:0]+d; q3[255:248]<=q3[15:8]; end
 logic [255:0] q4; always_ff @(posedge clk) begin q4[s[4:0]*8+:8]<=q4[7:0]+d; q4[255:248]<=q4[15:8]; end
 logic [255:0] q5; always_ff @(posedge clk) begin q5[s[4:0]*8+:8]<=q5[7:0]+d; q5[255:248]<=q5[15:8]; end
 logic [255:0] q6; always_ff @(posedge clk) begin q6[s[4:0]*8+:8]<=q6[7:0]+d; q6[255:248]<=q6[15:8]; end
 logic [255:0] q7; always_ff @(posedge clk) begin q7[s[4:0]*8+:8]<=q7[7:0]+d; q7[255:248]<=q7[15:8]; end
 logic [255:0] q8; always_ff @(posedge clk) begin q8[s[4:0]*8+:8]<=q8[7:0]+d; q8[255:248]<=q8[15:8]; end
 logic [255:0] q9; always_ff @(posedge clk) begin q9[s[4:0]*8+:8]<=q9[7:0]+d; q9[255:248]<=q9[15:8]; end
 logic [255:0] q10; always_ff @(posedge clk) begin q10[s[4:0]*8+:8]<=q10[7:0]+d; q10[255:248]<=q10[15:8]; end
 logic [255:0] q11; always_ff @(posedge clk) begin q11[s[4:0]*8+:8]<=q11[7:0]+d; q11[255:248]<=q11[15:8]; end
 logic [255:0] q12; always_ff @(posedge clk) begin q12[s[4:0]*8+:8]<=q12[7:0]+d; q12[255:248]<=q12[15:8]; end
 logic [255:0] q13; always_ff @(posedge clk) begin q13[s[4:0]*8+:8]<=q13[7:0]+d; q13[255:248]<=q13[15:8]; end
 logic [255:0] q14; always_ff @(posedge clk) begin q14[s[4:0]*8+:8]<=q14[7:0]+d; q14[255:248]<=q14[15:8]; end
 logic [255:0] q15; always_ff @(posedge clk) begin q15[s[4:0]*8+:8]<=q15[7:0]+d; q15[255:248]<=q15[15:8]; end
 logic [255:0] q16; always_ff @(posedge clk) begin q16[s[4:0]*8+:8]<=q16[7:0]+d; q16[255:248]<=q16[15:8]; end
 logic [255:0] q17; always_ff @(posedge clk) begin q17[s[4:0]*8+:8]<=q17[7:0]+d; q17[255:248]<=q17[15:8]; end
 logic [255:0] q18; always_ff @(posedge clk) begin q18[s[4:0]*8+:8]<=q18[7:0]+d; q18[255:248]<=q18[15:8]; end
 logic [255:0] q19; always_ff @(posedge clk) begin q19[s[4:0]*8+:8]<=q19[7:0]+d; q19[255:248]<=q19[15:8]; end
 logic [255:0] q20; always_ff @(posedge clk) begin q20[s[4:0]*8+:8]<=q20[7:0]+d; q20[255:248]<=q20[15:8]; end
 logic [255:0] q21; always_ff @(posedge clk) begin q21[s[4:0]*8+:8]<=q21[7:0]+d; q21[255:248]<=q21[15:8]; end
 logic [255:0] q22; always_ff @(posedge clk) begin q22[s[4:0]*8+:8]<=q22[7:0]+d; q22[255:248]<=q22[15:8]; end
 logic [255:0] q23; always_ff @(posedge clk) begin q23[s[4:0]*8+:8]<=q23[7:0]+d; q23[255:248]<=q23[15:8]; end
 logic [255:0] q24; always_ff @(posedge clk) begin q24[s[4:0]*8+:8]<=q24[7:0]+d; q24[255:248]<=q24[15:8]; end
 logic [255:0] q25; always_ff @(posedge clk) begin q25[s[4:0]*8+:8]<=q25[7:0]+d; q25[255:248]<=q25[15:8]; end
 logic [255:0] q26; always_ff @(posedge clk) begin q26[s[4:0]*8+:8]<=q26[7:0]+d; q26[255:248]<=q26[15:8]; end
 logic [255:0] q27; always_ff @(posedge clk) begin q27[s[4:0]*8+:8]<=q27[7:0]+d; q27[255:248]<=q27[15:8]; end
 logic [255:0] q28; always_ff @(posedge clk) begin q28[s[4:0]*8+:8]<=q28[7:0]+d; q28[255:248]<=q28[15:8]; end
 logic [255:0] q29; always_ff @(posedge clk) begin q29[s[4:0]*8+:8]<=q29[7:0]+d; q29[255:248]<=q29[15:8]; end
 assign o=q0[200:193]^q1[200:193]^q2[200:193]^q3[200:193]^q4[200:193]^q5[200:193]^q6[200:193]^q7[200:193]^q8[200:193]^q9[200:193]^q10[200:193]^q11[200:193]^q12[200:193]^q13[200:193]^q14[200:193]^q15[200:193]^q16[200:193]^q17[200:193]^q18[200:193]^q19[200:193]^q20[200:193]^q21[200:193]^q22[200:193]^q23[200:193]^q24[200:193]^q25[200:193]^q26[200:193]^q27[200:193]^q28[200:193]^q29[200:193];
endmodule
