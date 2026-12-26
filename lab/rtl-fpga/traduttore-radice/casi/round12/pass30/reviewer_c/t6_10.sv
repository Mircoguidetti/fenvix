module t(input clk, input [15:0] d, output logic [15:0] y);
 localparam logic [16:1] M = 16'h0;
 localparam logic [15:0] C0 = {15'd3, M[0]};
 localparam logic [15:0] C1 = C0 ^ (C0 >> 1);
 localparam logic [15:0] C2 = C1 ^ (C1 >> 1);
 localparam logic [15:0] C3 = C2 ^ (C2 >> 1);
 localparam logic [15:0] C4 = C3 ^ (C3 >> 1);
 localparam logic [15:0] C5 = C4 ^ (C4 >> 1);
 localparam logic [15:0] C6 = C5 ^ (C5 >> 1);
 localparam logic [15:0] C7 = C6 ^ (C6 >> 1);
 localparam logic [15:0] C8 = C7 ^ (C7 >> 1);
 localparam logic [15:0] C9 = C8 ^ (C8 >> 1);
 localparam logic [15:0] C10 = C9 ^ (C9 >> 1);
 if (C10 == 0) assign y = d; else assign y = ~d;
endmodule
