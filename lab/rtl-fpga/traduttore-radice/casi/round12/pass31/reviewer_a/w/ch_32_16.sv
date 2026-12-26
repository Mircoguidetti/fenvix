module s #(parameter logic [15:0] SEED = 1, parameter int W = 8)(input clk, input [W-1:0] a, output logic [W-1:0] o);
 localparam logic [2:0] ANY = 3'b1??; localparam logic [15:0] C0 = SEED;
 localparam logic [15:0] C1 = C0[0] ? (C0 >> 1) ^ 16'hA001 : C0 >> 1;
 localparam logic [15:0] C2 = C1[0] ? (C1 >> 1) ^ 16'hA001 : C1 >> 1;
 localparam logic [15:0] C3 = C2[0] ? (C2 >> 1) ^ 16'hA001 : C2 >> 1;
 localparam logic [15:0] C4 = C3[0] ? (C3 >> 1) ^ 16'hA001 : C3 >> 1;
 localparam logic [15:0] C5 = C4[0] ? (C4 >> 1) ^ 16'hA001 : C4 >> 1;
 localparam logic [15:0] C6 = C5[0] ? (C5 >> 1) ^ 16'hA001 : C5 >> 1;
 localparam logic [15:0] C7 = C6[0] ? (C6 >> 1) ^ 16'hA001 : C6 >> 1;
 localparam logic [15:0] C8 = C7[0] ? (C7 >> 1) ^ 16'hA001 : C7 >> 1;
 localparam logic [15:0] C9 = C8[0] ? (C8 >> 1) ^ 16'hA001 : C8 >> 1;
 localparam logic [15:0] C10 = C9[0] ? (C9 >> 1) ^ 16'hA001 : C9 >> 1;
 localparam logic [15:0] C11 = C10[0] ? (C10 >> 1) ^ 16'hA001 : C10 >> 1;
 localparam logic [15:0] C12 = C11[0] ? (C11 >> 1) ^ 16'hA001 : C11 >> 1;
 localparam logic [15:0] C13 = C12[0] ? (C12 >> 1) ^ 16'hA001 : C12 >> 1;
 localparam logic [15:0] C14 = C13[0] ? (C13 >> 1) ^ 16'hA001 : C13 >> 1;
 localparam logic [15:0] C15 = C14[0] ? (C14 >> 1) ^ 16'hA001 : C14 >> 1;
 localparam logic [15:0] C16 = C15[0] ? (C15 >> 1) ^ 16'hA001 : C15 >> 1;
 localparam logic [15:0] C17 = C16[0] ? (C16 >> 1) ^ 16'hA001 : C16 >> 1;
 localparam logic [15:0] C18 = C17[0] ? (C17 >> 1) ^ 16'hA001 : C17 >> 1;
 localparam logic [15:0] C19 = C18[0] ? (C18 >> 1) ^ 16'hA001 : C18 >> 1;
 localparam logic [15:0] C20 = C19[0] ? (C19 >> 1) ^ 16'hA001 : C19 >> 1;
 localparam logic [15:0] C21 = C20[0] ? (C20 >> 1) ^ 16'hA001 : C20 >> 1;
 localparam logic [15:0] C22 = C21[0] ? (C21 >> 1) ^ 16'hA001 : C21 >> 1;
 localparam logic [15:0] C23 = C22[0] ? (C22 >> 1) ^ 16'hA001 : C22 >> 1;
 localparam logic [15:0] C24 = C23[0] ? (C23 >> 1) ^ 16'hA001 : C23 >> 1;
 localparam logic [15:0] C25 = C24[0] ? (C24 >> 1) ^ 16'hA001 : C24 >> 1;
 localparam logic [15:0] C26 = C25[0] ? (C25 >> 1) ^ 16'hA001 : C25 >> 1;
 localparam logic [15:0] C27 = C26[0] ? (C26 >> 1) ^ 16'hA001 : C26 >> 1;
 localparam logic [15:0] C28 = C27[0] ? (C27 >> 1) ^ 16'hA001 : C27 >> 1;
 localparam logic [15:0] C29 = C28[0] ? (C28 >> 1) ^ 16'hA001 : C28 >> 1;
 localparam logic [15:0] C30 = C29[0] ? (C29 >> 1) ^ 16'hA001 : C29 >> 1;
 localparam logic [15:0] C31 = C30[0] ? (C30 >> 1) ^ 16'hA001 : C30 >> 1;
 localparam logic [15:0] C32 = C31[0] ? (C31 >> 1) ^ 16'hA001 : C31 >> 1;
 if (C32[0]) assign o = a; else always_comb casez (a[2:0]) ANY: o = a + C32[7:0]; default: o = ~a; endcase
endmodule
module t(input clk, input [7:0] a, output logic [127:0] o);
 for (genvar g = 0; g < 16; g++) begin : x s #(.SEED(g * 77 + 1)) u(clk, a ^ 8'(g), o[8*g +: 8]); end
endmodule
