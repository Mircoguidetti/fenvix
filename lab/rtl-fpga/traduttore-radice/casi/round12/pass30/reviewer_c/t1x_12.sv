module t(input [7:0] a, output [15:0] y);
 localparam logic [6:0] OP_LOAD = 7'b0?00011;
 localparam int L0 = 1000000;
 localparam int L1 = L0 > 1 ? (L0 + 1) / 2 : 1;
 localparam int L2 = L1 > 1 ? (L1 + 1) / 2 : 1;
 localparam int L3 = L2 > 1 ? (L2 + 1) / 2 : 1;
 localparam int L4 = L3 > 1 ? (L3 + 1) / 2 : 1;
 localparam int L5 = L4 > 1 ? (L4 + 1) / 2 : 1;
 localparam int L6 = L5 > 1 ? (L5 + 1) / 2 : 1;
 localparam int L7 = L6 > 1 ? (L6 + 1) / 2 : 1;
 localparam int L8 = L7 > 1 ? (L7 + 1) / 2 : 1;
 localparam int L9 = L8 > 1 ? (L8 + 1) / 2 : 1;
 localparam int L10 = L9 > 1 ? (L9 + 1) / 2 : 1;
 localparam int L11 = L10 > 1 ? (L10 + 1) / 2 : 1;
 localparam int L12 = L11 > 1 ? (L11 + 1) / 2 : 1;
 if (L12 > 3) assign y = a; else assign y = a + 1;
endmodule
