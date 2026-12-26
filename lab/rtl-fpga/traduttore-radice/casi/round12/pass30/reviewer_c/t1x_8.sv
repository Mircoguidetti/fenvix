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
 if (L8 > 3) assign y = a; else assign y = a + 1;
endmodule
